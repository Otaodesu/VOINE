import 'package:audio_service/audio_service.dart';

import '../character_select_sheet/user_icon.dart' show loadUserIconMap;

/// audio_serviceを起動してインスタンスを取得する関数
Future<MyAudioHandler> initAudioService() async {
  return await AudioService.init(
    builder: () => MyAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.example.voine.channel.audioForSynthesizer',
      androidNotificationChannelName: '音声合成中プレイリストの操作パネル',
      androidNotificationIcon: 'drawable/ic_launcher_foreground',
      androidNotificationOngoing: true,
    ),
  );
}

class MyAudioHandler extends BaseAudioHandler {
  // OS/通知からの操作を受け取るコールバック
  void Function()? onPlayPressed;
  void Function()? onPausePressed;
  void Function()? onSkipToNextPressed;
  void Function()? onSkipToPreviousPressed;
  void Function(Duration position)? onSeeked;
  void Function()? onStopPressed;
  void Function()? onTaskRemovedCallback;

  MyAudioHandler() {
    // 初期状態の設定
    playbackState.add(
      PlaybackState(
        controls: [MediaControl.skipToPrevious, MediaControl.play, MediaControl.skipToNext],
        androidCompactActionIndices: const [0, 1, 2],
        systemActions: const {MediaAction.seek},
        processingState: AudioProcessingState.idle,
        playing: false,
      ),
    );
  }

  /// 再生中の楽曲情報を外部から設定
  Future<void> setMusicInfo({
    required String id,
    required String textForDisplay,
    required int styleId,
    required String artist,
    Duration? duration,
  }) async {
    final iconMap = await loadUserIconMap();
    final iconPath = iconMap[styleId];
    final iconUri = (iconPath != null) ? Uri.file(iconPath) : null;

    final item = MediaItem(id: id, title: textForDisplay, artist: artist, artUri: iconUri, duration: duration);

    mediaItem.add(item);
  }

  /// アイドル（再生終了/停止）状態に更新
  void setIdle() {
    playbackState.add(
      playbackState.value.copyWith(
        controls: [MediaControl.skipToPrevious, MediaControl.play, MediaControl.skipToNext],
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1, 2],
        processingState: AudioProcessingState.idle,
        playing: false,
        updatePosition: Duration.zero,
      ),
    );
  }

  /// 再生位置や再生/停止状態を外部から更新
  void setPosition({
    required Duration position,
    bool isPlaying = true,
    AudioProcessingState processingState = AudioProcessingState.ready,
  }) {
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (isPlaying) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1, 2],
        processingState: processingState,
        playing: isPlaying,
        updatePosition: position,
      ),
    );
  }

  /// 再生/停止状態のみを外部から更新
  void setPlayingOrNot(bool isPlaying) {
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (isPlaying) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        playing: isPlaying,
        // 切り替え時点の再生位置で同期させる（重要）
        updatePosition: playbackState.value.position,
      ),
    );
  }

  // --- OS / 通知からのアクションハンドラ ---

  @override
  Future<void> play() async {
    onPlayPressed?.call();
  }

  @override
  Future<void> pause() async {
    onPausePressed?.call();
  }

  @override
  Future<void> seek(Duration position) async {
    onSeeked?.call(position);
  }

  @override
  Future<void> skipToNext() async {
    onSkipToNextPressed?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    onSkipToPreviousPressed?.call();
  }

  @override
  Future<void> stop() async {
    onStopPressed?.call();
    await super.stop();
  }

  @override
  Future<void> onTaskRemoved() async {
    onTaskRemovedCallback?.call();
    await super.onTaskRemoved();
  }
}
