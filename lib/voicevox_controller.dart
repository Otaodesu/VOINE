import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:voicevox_flutter/voicevox_flutter.dart';

import 'audio_query_type/audio_query_type.dart';
import 'const/vvm_location.dart';

// パッケージから assets/ にアクセスできないことが判明したのでここでファイルを操作することにした
class VoicevoxFlutterController {
  VoicevoxFlutterController() {
    _initialize();
  }
  late final VoicevoxFlutter _voicevoxFlutter;

  /// late変数の初期化が完了するまでは足止めしなければならない。Completerを使って通知してみる。アプリ起動後自動で音声合成し始めるのでここにもいる！
  final _initializationCompleter = Completer();

  // オリチャー: モデルが必要になってからメモリ上に展開する
  final List<String> _loadedModelNames = []; // "0.vvm" とか

  /// 同じモデルを2回ロードするとクラッシュするため、[_prepareModel]が二重に動作しないようにしなければならない。アクセント編集スライダーによって[inferPitchAndLength]が連打されることで、これが実際に起こってしまった！
  bool _isModelLoading = false;

  /// voicevox_flutterを起動する
  Future<void> _initialize() async {
    await Future.delayed(Duration(milliseconds: 100)); // アプリ起動直後に処理が集中しないように

    debugPrint('${DateTime.now()}😋VoicevoxFlutterを起動します…');
    _voicevoxFlutter = VoicevoxFlutter();

    // アセットからアプリケーションディレクトリに `open_jtalk_dict` をコピーする
    final openJTalkDictDir = Directory('${(await getApplicationSupportDirectory()).path}/open_jtalk_dic_utf_8-1.11');
    if (!openJTalkDictDir.existsSync()) {
      openJTalkDictDir.createSync();

      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final allAssets = assetManifest.listAssets();

      final openJTalkAssets = allAssets.where((e) => e.contains('assets/open_jtalk_dic_utf_8-1.11')).toList();

      for (final eachPath in openJTalkAssets) {
        final data = await rootBundle.load(eachPath); // 別isolateの中ではrootBundleが動かんらしい
        final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File('${openJTalkDictDir.path}/${p.basename(eachPath)}').writeAsBytes(bytes);
      }
    }
    await _voicevoxFlutter.initialize(openJTalkDictDir: openJTalkDictDir);
    debugPrint('${DateTime.now()}🥰VoicevoxFlutterが起動しました！');

    _initializationCompleter.complete(); // しっかり報告する🫡
  }

  /// テキストから AudioQuery を生成する。モデルが未ダウンロードならnullを返す。
  Future<AudioQuery?> textToAudioQuery({required String text, required int styleId}) async {
    await _initializationCompleter.future; // 起動が完了するまで待つ
    final couldLoad = await _prepareModel(styleId: styleId);
    if (!couldLoad) {
      return null;
    }
    final output = await _voicevoxFlutter.textToAudioQuery(text: text, styleId: styleId);
    final Map<String, dynamic> audioQueryDynamic = jsonDecode(output);

    return AudioQuery.fromJson(audioQueryDynamic);
  }

  /// AudioQuery から音声合成する
  // Future<File?> audioQueryToWav({required AudioQuery audioQuery, required int styleId}) async {
  //   await _initializationCompleter.future;
  //   final couldLoad = await _prepareModel(styleId: styleId);
  //   if (!couldLoad) {
  //     return null;
  //   }
  //   final encodedJson = jsonEncode(audioQuery.toJson());
  //   final wavFile = await _navigateWavCache(audioQuery);
  //   await _voicevoxFlutter.audioQueryToWav(audioQuery: encodedJson, styleId: styleId, output: wavFile);
  //   return wavFile;
  // }

  /// AccentPhrasesのpitchとlengthをaccentに合わせて再生成する。
  Future<List<AccentPhrase>?> inferPitchAndLength({
    required List<AccentPhrase> targetAccentPhrases,
    required int styleId,
  }) async {
    await _initializationCompleter.future;
    final couldLoad = await _prepareModel(styleId: styleId);
    if (!couldLoad) {
      return null;
    }

    final jsonString = jsonEncode(targetAccentPhrases);
    final asString = await _voicevoxFlutter.inferPitchAndLength(accentPhrases: jsonString, styleId: styleId);

    final List<dynamic> asDynamicList = jsonDecode(asString);

    final regeneratedAccentPhrases = <AccentPhrase>[];
    for (final picked in asDynamicList) {
      final regeneratedAccentPhrase = AccentPhrase.fromJson(picked);
      regeneratedAccentPhrases.add(regeneratedAccentPhrase);
    }
    return regeneratedAccentPhrases;
  }

  /// AudioQuery から PCM 形式のストリームを生成する
  Future<Stream<Uint8List>?> audioQueryToPCMStream({
    required AudioQuery audioQuery,
    required int styleId,
    Duration start = Duration.zero,
    Duration? end,
    required Duration chunkDuration,
  }) async {
    // まずはキャッシュがあるか探してみる。キャッシュは先頭から最後まで生成したときだけ保存するようにしてある
    if (start == Duration.zero && end == null) {
      final wavCache = await tryToFindWavCache(audioQuery);
      if (wavCache != null) {
        return getPcmStreamFromWavFile(wavCache);
      }
    }

    // キャッシュがなかった場合はちゃんと生成する
    await _initializationCompleter.future;
    final couldLoad = await _prepareModel(styleId: styleId);
    if (!couldLoad) {
      return null;
    }

    final encodedJson = jsonEncode(audioQuery.toJson());

    return _voicevoxFlutter.audioQueryToPCMStream(
      audioQuery: encodedJson,
      styleId: styleId,
      start: start,
      end: end,
      chunkDuration: chunkDuration,
    );
  }

  /// AudioQuery から音声の総尺（Duration）を取得する
  Future<Duration?> audioQueryToAudioDuration({required AudioQuery audioQuery, required int styleId}) async {
    await _initializationCompleter.future;
    final couldLoad = await _prepareModel(styleId: styleId);
    if (!couldLoad) {
      return null;
    }
    final encodedJson = jsonEncode(audioQuery.toJson());
    return await _voicevoxFlutter.audioQueryToAudioDuration(audioQuery: encodedJson, styleId: styleId);
  }

  // 必要なVVMモデルを探してロードする関数。モデルが必要になる前に実行すること。モデルが未ダウンロードのときにfalseを返すのでうまく対処すること。
  Future<bool> _prepareModel({required int styleId}) async {
    await _initializationCompleter.future; // 呼び出し元と二重になる説あるが一応置いとく

    final requiredModelFile = await navigateVvmFile(styleId);

    if (requiredModelFile == null) {
      throw Exception('😫このstyleId: $styleIdに対応するVVMモデルがどれなのかわかりません');
    }

    if (!await requiredModelFile.exists()) {
      debugPrint('😿VVMモデル${requiredModelFile.path}はまだダウンロードされていないようです…');
      return false;
    }

    while (_isModelLoading) {
      debugPrint('😴モデルの読み込み中っぽいのでちょっと待ちます！');
      await Future.delayed(Duration(milliseconds: 100));
    }

    if (_loadedModelNames.contains(p.basename(requiredModelFile.path))) {
      return true;
    }

    debugPrint('${DateTime.now()}😸VVMファイル${requiredModelFile.path}が必要になったので読み込みます');

    _isModelLoading = true; // 👻
    await _voicevoxFlutter.loadVoiceModel(modelFile: requiredModelFile); // ↕️モデル読み込みの時間経過あり
    _isModelLoading = false; // 👻

    debugPrint('${DateTime.now()}😹VVMファイル${requiredModelFile.path}を読み込みました');

    _loadedModelNames.add(p.basename(requiredModelFile.path));
    return true;
  }

  void dispose() {
    _voicevoxFlutter.dispose();
  }
}

/// AudioQueryに対応するキャッシュ済みWAVファイルを取得する。見つからなければnullを返す。
Future<File?> tryToFindWavCache(AudioQuery audioQuery) async {
  final cache = await _navigateWavCache(audioQuery);

  if (await cache.exists()) {
    return cache;
  } else {
    return null;
  }

  /// [_navigateWavCache]をグローバル関数にしてもいいけどどうせキャッシュが存在するか確認するからこうしてみた
}

/// AudioQueryに対応するWAVの保存先を案内する。
Future<File> _navigateWavCache(AudioQuery audioQuery) async {
  final jsonString = jsonEncode(audioQuery.toJson());
  final bytes = utf8.encode(jsonString);
  final digest = md5.convert(bytes);
  final hash = digest.toString();
  final cacheLocation = File('${(await getTemporaryDirectory()).path}/$hash.wav');

  return cacheLocation;
}

/// PCMデータをWAV形式に変換してキャッシュに保存する。先頭から最後まで生成したときだけキャッシュに保存すること！
Future<void> savePcmChunksAsWavCache({required AudioQuery audioQuery, required BytesBuilder pcmChunks}) async {
  final pcmBytes = pcmChunks.toBytes();
  final wavHeader = _createWavHeader(dataLength: pcmBytes.length);
  final builder = BytesBuilder(copy: false);
  builder.add(wavHeader);
  builder.add(pcmBytes);
  final cacheFile = await _navigateWavCache(audioQuery);
  await cacheFile.writeAsBytes(builder.takeBytes());
}

/// PCM16形式のバイト列に44バイトのWAVヘッダを付加する
Uint8List _createWavHeader({
  required int dataLength,
  int sampleRate = 24000,
  int numChannels = 1,
  int bitsPerSample = 16,
}) {
  final byteRate = sampleRate * numChannels * (bitsPerSample ~/ 8);
  final blockAlign = numChannels * (bitsPerSample ~/ 8);
  final totalAudioLen = dataLength + 36;

  final header = ByteData(44);
  // "RIFF"
  header.setUint8(0, 0x52);
  header.setUint8(1, 0x49);
  header.setUint8(2, 0x46);
  header.setUint8(3, 0x46);
  header.setUint32(4, totalAudioLen, Endian.little);
  // "WAVE"
  header.setUint8(8, 0x57);
  header.setUint8(9, 0x41);
  header.setUint8(10, 0x56);
  header.setUint8(11, 0x45);
  // "fmt "
  header.setUint8(12, 0x66);
  header.setUint8(13, 0x6d);
  header.setUint8(14, 0x74);
  header.setUint8(15, 0x20);
  header.setUint32(16, 16, Endian.little); // SubChunk1Size (16 for PCM)
  header.setUint16(20, 1, Endian.little); // AudioFormat (1 for PCM)
  header.setUint16(22, numChannels, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, byteRate, Endian.little);
  header.setUint16(32, blockAlign, Endian.little);
  header.setUint16(34, bitsPerSample, Endian.little);
  // "data"
  header.setUint8(36, 0x64);
  header.setUint8(37, 0x61);
  header.setUint8(38, 0x74);
  header.setUint8(39, 0x61);
  header.setUint32(40, dataLength, Endian.little);

  return header.buffer.asUint8List();
}

/// WAVファイルからPCMデータ部分のみをStream<Uint8List>として取り出す関数
Stream<Uint8List> getPcmStreamFromWavFile(File wavFile) async* {
  final raf = await wavFile.open(mode: FileMode.read);

  int dataOffset = 0;
  int dataLength = 0;

  try {
    // 1. RIFFヘッダーのチェック (12バイト)
    final headerBytes = await raf.read(12);
    if (headerBytes.length < 12) {
      throw const FormatException('ファイルサイズが小さすぎます。');
    }

    final riff = String.fromCharCodes(headerBytes.sublist(0, 4));
    final wave = String.fromCharCodes(headerBytes.sublist(8, 12));

    if (riff != 'RIFF' || wave != 'WAVE') {
      throw const FormatException('有効なWAVファイルではありません。');
    }

    // 2. "data" チャンクを検索
    final fileLength = await raf.length();
    while (await raf.position() < fileLength) {
      final chunkHeader = await raf.read(8);
      if (chunkHeader.length < 8) break;

      final chunkData = ByteData.sublistView(chunkHeader);
      final chunkId = String.fromCharCodes(chunkHeader.sublist(0, 4));
      // サイズはリトルエンディアンで格納されている
      final chunkSize = chunkData.getUint32(4, Endian.little);

      if (chunkId == 'data') {
        dataOffset = await raf.position();
        dataLength = chunkSize;
        break;
      } else {
        // 次のチャンクへスキップ (WAVチャンクは2バイトアライメント)
        final currentPos = await raf.position();
        final paddedSize = chunkSize + (chunkSize % 2);
        await raf.setPosition(currentPos + paddedSize);
      }
    }

    if (dataLength == 0) {
      throw const FormatException('PCM "data" チャンクが見つかりませんでした。');
    }
  } finally {
    // チャンク特定用に開いたRandomAccessFileを閉じる
    await raf.close();
  }

  // 3. PCMデータ部分の範囲のみをStreamとして読み出してyieldする
  final stream = wavFile.openRead(dataOffset, dataOffset + dataLength);

  await for (final chunk in stream) {
    if (chunk is Uint8List) {
      yield chunk;
    } else {
      yield Uint8List.fromList(chunk);
    }
  }
}
