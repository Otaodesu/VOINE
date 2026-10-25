import 'dart:async';

import 'package:flutter_sound/flutter_sound.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../audio_query_type/audio_query_type.dart';
import '../../message_synthesizer/chunk_duration_preference.dart';
import '../../voicevox_controller.dart';
import 'phrase_start_duration.dart';

class PreviewPlayer {
  PreviewPlayer({required this.voicevoxInstance, required this.onStateUpdated, required this.onPreviewStarted});

  final VoicevoxFlutterController voicevoxInstance;

  /// プレビュー再生が始まったタイミングで通知する
  final void Function() onPreviewStarted;

  /// UIの状態を更新したいときに通知する
  final void Function() onStateUpdated;

  bool isVoicevoxBusy = false;
  bool isPlaying = false;

  final _soundPlayer = FlutterSoundPlayer();
  StreamSubscription<PlaybackDisposition>? _progressSubscription;

  /// 同時に2つ以上音声合成/再生しないようにIDで制御する
  DateTime? _synthesisStartTimeAsRequestId;

  /// ストリーミング音声合成を利用してプレビュー再生する！
  void play({
    required AudioQuery audioQuery,
    required int styleId,
    required int startAccentPhraseIndex,
    required int endAccentPhraseIndex,
  }) async {
    await _soundPlayer.stopPlayer();

    final startDuration = calculatePhraseStartDuration(
      audioQuery: audioQuery,
      accentPhraseIndex: startAccentPhraseIndex,
    );

    final endDuration = calculatePhraseStartDuration(
      audioQuery: audioQuery,
      accentPhraseIndex: endAccentPhraseIndex + 1, // AccentPhraseの「開始」タイミングを算出する関数のため
    );

    // とりま: calculatePhraseStartDurationには+方向の誤差があり、実際の音声の長さを超えるDurationをendに突っ込んでエラーになるため
    final trick = endAccentPhraseIndex == audioQuery.accentPhrases.length - 1 ? null : endDuration;

    isVoicevoxBusy = true;
    onStateUpdated();

    final chunkDuration = await loadChunkDurationSetting();

    final stream = await voicevoxInstance.audioQueryToPCMStream(
      audioQuery: audioQuery,
      styleId: styleId,
      chunkDuration: chunkDuration,
      start: startDuration,
      end: trick,
    );

    if (stream == null) {
      await Fluttertoast.showToast(msg: 'エラー: 音声モデルが必要です');
      return;
    }

    final mySynthesisStartTime = DateTime.now();
    _synthesisStartTimeAsRequestId = mySynthesisStartTime;

    var isFirstChunk = true;

    try {
      await for (final chunk in stream) {
        /// 自分の開始時刻と異なる時刻が [_synthesisStartTimeAsRequestId] に入っていたら同時に動かないように停止する
        if (_synthesisStartTimeAsRequestId != mySynthesisStartTime) {
          break;
        }

        if (isFirstChunk) {
          isFirstChunk = false;

          if (!_soundPlayer.isOpen()) {
            await _soundPlayer.openPlayer();
          }

          await _soundPlayer.startPlayerFromStream(
            codec: Codec.pcm16,
            numChannels: 1,
            sampleRate: 24000,
            bufferSize: 1024,
            interleaved: true,
          );

          final audioDuration = endDuration - startDuration;
          await _subscribePlayerState(audioDuration: audioDuration);

          if (audioDuration > Duration(seconds: 1)) {
            isPlaying = true; // 短い音声をプレビューすると再生ボタンがチカチカ切り替わるため
          }
          onPreviewStarted();
          onStateUpdated();
        }

        // チャンクを流し込む
        _soundPlayer.uint8ListSink?.add(chunk);
      }
    } catch (error) {
      await Fluttertoast.showToast(msg: 'エラー: $error');
    }

    isVoicevoxBusy = false;
    onStateUpdated();
  }

  /// チャンクの追加が終わった後も動いてプレーヤーが再生完了するまで監視する
  Future<void> _subscribePlayerState({required Duration audioDuration}) async {
    // 購読間隔を設定
    await _soundPlayer.setSubscriptionDuration(const Duration(milliseconds: 100));

    // 既存の購読があればキャンセルして再登録
    await _progressSubscription?.cancel();

    _progressSubscription = _soundPlayer.onProgress?.listen((event) async {
      final position = event.position;
      if (position >= audioDuration) {
        isPlaying = false;
        onStateUpdated();

        await _soundPlayer.stopPlayer();
      }
    });
  }

  void stop() async {
    _synthesisStartTimeAsRequestId = null;

    // サブスクリプションを破棄する
    await _progressSubscription?.cancel();
    _progressSubscription = null;
    await _soundPlayer.stopPlayer();
    isPlaying = false;
    onStateUpdated();
  }

  void dispose() async {
    _synthesisStartTimeAsRequestId = null;

    await _progressSubscription?.cancel();
    _progressSubscription = null;
    await _soundPlayer.closePlayer();
  }
}
