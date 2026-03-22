import 'dart:async';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:just_audio/just_audio.dart';

import '../../audio_query_type/audio_query_type.dart';
import '../../voicevox_controller.dart';
import 'pick_accent_phrase.dart';

/// 生成中に複数のリクエストが送られてきた場合は最後のリクエストにのみ反応する
/// これによって変更前のAudioQueryの音が鳴ってしまう不自然なパターンを減らせるはず
class PreviewPlayer {
  PreviewPlayer({
    required this.styleId,
    required this.voicevoxInstance,
    required this.onBusyOrFreeUpdated,
    required this.onPreviewStarted,
  }) {
    _previewPlayDaemon();
  }

  final VoicevoxFlutterController voicevoxInstance;
  final int styleId;

  /// プレビュー再生が始まったタイミングで通知する
  final void Function() onPreviewStarted;

  ///[isVoicevoxBusy]の値を更新したときに通知する（手動）
  final void Function() onBusyOrFreeUpdated;
  bool isVoicevoxBusy = false;

  final _player = AudioPlayer();
  AudioQuery? _previewRequestedAudioQuery;

  /// 史上最悪のギミック。変数名を長くすることで闇を覆い隠そうとしている
  final _previewRequestedAudioQueryUpdatedCompleters = <Completer>[Completer()];

  /// 実際に音が鳴るかはタイミング次第！祈ってください。(pray)
  void requestPlay({required AudioQuery audioQuery, required int targetAccentPhraseIndex}) {
    _previewRequestedAudioQuery = pickSelectedAccentPhrase(
      audioQuery: audioQuery,
      targetAccentPhraseIndex: targetAccentPhraseIndex,
    );

    if (!_previewRequestedAudioQueryUpdatedCompleters.last.isCompleted) {
      _previewRequestedAudioQueryUpdatedCompleters.last.complete();
    }
  }

  Future<void> _previewPlayDaemon() async {
    while (true) {
      print('👻プレビュー待機を開始します👻');
      await _previewRequestedAudioQueryUpdatedCompleters.last.future;
      print('👻プレビュー対象が更新されました👻');

      final pickedQuery = _previewRequestedAudioQuery;

      if (pickedQuery == null) {
        _previewRequestedAudioQueryUpdatedCompleters.add(Completer());
        continue;
      }

      // 問答無用で縮める
      final optimizedQuery = pickedQuery.copyWith(prePhonemeLength: 0.05, postPhonemeLength: 0.05);

      var cache = await tryToFindWavCache(optimizedQuery);

      if (cache == null) {
        isVoicevoxBusy = true;
        onBusyOrFreeUpdated();

        cache = await voicevoxInstance.audioQueryToWav(audioQuery: optimizedQuery, styleId: styleId);

        isVoicevoxBusy = false;
        onBusyOrFreeUpdated();
      }

      if (cache == null) {
        await Fluttertoast.showToast(msg: 'エラー: 音声モデルが必要です');
        _previewRequestedAudioQueryUpdatedCompleters.add(Completer());
        continue;
      }

      // 生成中にリクエストが変更された場合は再生しない。もったいないけど…
      if (pickedQuery != _previewRequestedAudioQuery) {
        continue;
      }

      await _player.setFilePath(cache.path);
      unawaited(_player.play());
      onPreviewStarted();

      _previewRequestedAudioQueryUpdatedCompleters.add(Completer());
      // Completerは一度completedにすると再利用できないので、リストにして新品を追加し続けることで解決した👻
    }
  }
}
