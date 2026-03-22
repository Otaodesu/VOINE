import 'dart:async';
import 'dart:io';

import '../audio_query_type/audio_query_type.dart';
import '../text_dictionary_editor.dart' show convertTextToSerif;
import '../voicevox_controller.dart';
import 'audio_handler.dart';

class SynthesizerForChat {
  SynthesizerForChat({required this.voicevoxInstance}) {
    _initialize();
  }

  final VoicevoxFlutterController voicevoxInstance; // 起動済みのインスタンスを注入してもらう

  late MyAudioHandler _audioHandler;
  bool isFirstPlay = true; // 起動後初回だけ.playするため

  /// 😆音声合成を行う主役のメソッド。AudioQueryを返す。モデルが未ダウンロードならnullを返す。
  Future<AudioQuery?> synthesizeFromText({required String text, required int speakerId}) async {
    final serif = await convertTextToSerif(text); // 読み方辞書を適用する.
    final audioQuery = await voicevoxInstance.textToAudioQuery(text: serif, styleId: speakerId); // AudioQueryを生成してもらう
    if (audioQuery == null) {
      return null;
    }

    // AudioQueryが用意できたのであとはまかせた
    await synthesizeFromAudioQuery(audioQuery: audioQuery, speakerId: speakerId, textForDisplay: text);
    // ↕️時間経過あり
    return audioQuery;
  }

  /// 😋AudioQuery以外が入ってくるとクラッシュする。モデルが未ダウンロードならfalseを返す。
  Future<bool> synthesizeFromAudioQuery({
    required AudioQuery audioQuery,
    required int speakerId,
    required String textForDisplay, // 通知欄の再生パネルに表示するため
  }) async {
    final cacheFile = await tryToFindWavCache(audioQuery);

    final File voiceFile;
    if (cacheFile == null) {
      // 音声を生成してキャッシュに保存してもらう
      final generatedFile = await voicevoxInstance.audioQueryToWav(audioQuery: audioQuery, styleId: speakerId);
      // ↕️時間経過あり
      if (generatedFile == null) {
        return false;
      } else {
        voiceFile = generatedFile;
      }
    } else {
      voiceFile = cacheFile; // キャッシュがあるならそっちを使う
    }

    await _audioHandler.addVoiceFileToQueue(voiceFile: voiceFile, textForDisplay: textForDisplay, styleId: speakerId);

    if (isFirstPlay) {
      unawaited(_audioHandler.play());
      isFirstPlay = false;
    }

    return true;
  }

  void _initialize() async {
    _audioHandler = await initAudioService();
  }
}

// （下ほど新しいコメント）.
// ユーザーが入力したものは「テキスト」、音声合成に最適化したものは「セリフ」。…もうごっちゃです.
// 読み方辞書を用いたテキスト→セリフ変換をこっちに持ってきた。辞書の変更がリアルタイムに反映されるようになるが流用性は薄れる.
// 推奨環境はSnapdragon865、RAM6GB。長文の分割合成時にかろうじて追いつかずに生成できる
// service.dartを改造して、モデルを必要になったタイミングでRAMにロードするようにした。生成中2.5GBが1.2GBまで軽量化！

// Perfetto UIでCPUコアの駆動状況が見れる。以下はcpuNumThreads: 4、同時オーダー数: 1での音声合成に使われていそうなコア数
// TensorG1 (big2+mid2+little4)… big2+mid2
// Snapdragon865 (big1+mid3+little4)… big1+mid3
// Snapdragon765G (big1+mid1+little6)… big1(だけ！？)
// Snapdragon680 (mid4+little4)… mid4
// Snapdragon720G (mid2+little6)… mid2(だけ！？)
// Snapdragon450 (mid8)… mid4
// Snapdragon808 (mid2+little4)… mid2+little2
// Snapdragon820 (mid2+little2)… mid2

// キャッシュを活用するならmessageにaudioQueryが格納されているか否か、生成済みのwavがキャッシュされているか否かによって4パターンの動作が要求される。
// A: クエリがない、キャッシュがない （入力欄から送信したとき）
// B: クエリがない、キャッシュがある （入力欄から送信したテキストが以前生成したテキストと偶然ダブっていたとき）
// C: クエリがある、キャッシュがない （他のデバイスで編集したzrprojをインポートしたとき。これに対応すれば無理やり話速を変更することも可能になる）
// D: クエリがある、キャッシュがある （《この先すべてを音声合成する》を行ったとき）
// これらパターンのうち、クエリがあるかはmain側で分岐、キャッシュから再生するかはこのクラス側で分岐するようにしてみた。
// 読み方辞書の変更を反映したいときは《話者を変更する》で一応できるはず…🫠

// ひさびさにこのアプリを引っ張り出すも当然のようにFlutterの破壊的変更でビルドできず。空のサンプルアプリから作り直してたらなんとVOICEVOX Core 0.16.0にAndroid向けビルドが出てるのを発見！
// voicevox_flutterを改造して、ついに ずんだもん（へろへろ） に対応できた！
