import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../character_select_sheet/user_icon.dart' show loadUserIconMap;

// audio_serviceを導入し、通知バーから一時停止/スキップを行えるようにした。
// https://github.com/suragch/flutter_audio_service_demo/blob/master/final/lib/services/audio_handler.dart (8ae2d18) より。まるごと引っ張ってきた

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
  final _player = AudioPlayer(); // just_audioをラッピングして動作を監視することでOSとの連携が可能になる…という解釈…？

  MyAudioHandler() {
    _notifyAudioHandlerAboutPlaybackEvents();
    _listenForDurationChanges();
    _listenForCurrentSongIndexChanges();
    _listenForSequenceStateChanges();
  }

  /// MediaItemとかいう型をできるだけ取り扱わなくて済むようにここに変換処理を隠した。[addQueueItem]自体はなんかaudio_serviceと結びついてそうなので破壊しないことにした
  Future<void> addVoiceFileToQueue({
    required File voiceFile,
    required String textForDisplay,
    required int styleId,
  }) async {
    // アルバムアートのかわりにユーザーアイコンを表示する。密結合！ でも面白そうだったから…
    final iconMap = await loadUserIconMap();
    final iconPath = iconMap[styleId];

    final Uri? iconUri;

    if (iconPath == null) {
      iconUri = null;
    } else {
      iconUri = Uri.file(iconPath);
    }

    await addQueueItem(MediaItem(id: voiceFile.path, title: textForDisplay, album: '音声合成中プレイリスト', artUri: iconUri));
  }

  void _notifyAudioHandlerAboutPlaybackEvents() {
    _player.playbackEventStream.listen((PlaybackEvent event) {
      playbackState.add(
        playbackState.value.copyWith(
          controls: [
            MediaControl.skipToPrevious,
            if (_player.playing) MediaControl.pause else MediaControl.play,
            MediaControl.skipToNext,
          ],
          androidCompactActionIndices: const [0, 1, 2], // controlsの項目数減らしてみたのでそれに追従
          systemActions: const {MediaAction.seek},
          processingState: const {
            ProcessingState.idle: AudioProcessingState.idle,
            ProcessingState.loading: AudioProcessingState.loading,
            ProcessingState.buffering: AudioProcessingState.buffering,
            ProcessingState.ready: AudioProcessingState.ready,
            ProcessingState.completed: AudioProcessingState.completed,
          }[_player.processingState]!,
          playing: _player.playing,
          updatePosition: _player.position,
          bufferedPosition: _player.bufferedPosition,
          queueIndex: event.currentIndex,
        ),
      );
    });
  }

  void _listenForDurationChanges() {
    _player.durationStream.listen((duration) {
      var index = _player.currentIndex;
      final newQueue = queue.value;
      if (index == null || newQueue.isEmpty) return;
      if (_player.shuffleModeEnabled) {
        index = _player.shuffleIndices.indexOf(index);
      }
      final oldMediaItem = newQueue[index];
      final newMediaItem = oldMediaItem.copyWith(duration: duration);
      newQueue[index] = newMediaItem;
      queue.add(newQueue);
      mediaItem.add(newMediaItem);
    });
  }

  void _listenForCurrentSongIndexChanges() {
    _player.currentIndexStream.listen((index) {
      final playlist = queue.value;
      if (index == null || playlist.isEmpty) return;
      if (_player.shuffleModeEnabled) {
        index = _player.shuffleIndices.indexOf(index);
      }
      mediaItem.add(playlist[index]);
    });
  }

  void _listenForSequenceStateChanges() {
    _player.sequenceStateStream.listen((SequenceState? sequenceState) {
      final sequence = sequenceState?.effectiveSequence;
      if (sequence == null || sequence.isEmpty) return;
      final items = sequence.map((source) => source.tag as MediaItem);
      queue.add(items.toList());
    });
  }

  @override
  Future<void> addQueueItem(MediaItem mediaItem) async {
    // manage Just Audio
    final audioSource = AudioSource.file(
      mediaItem.id, // これがファイルパス
      tag: mediaItem,
    );
    await _player.addAudioSource(audioSource);

    // notify system
    final newQueue = queue.value..add(mediaItem);
    queue.add(newQueue);
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    // manage Just Audio
    await _player.removeAudioSourceAt(index);

    // notify system
    final newQueue = queue.value..removeAt(index);
    queue.add(newQueue);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    if (_player.shuffleModeEnabled) {
      index = _player.shuffleIndices[index];
    }
    await _player.seek(Duration.zero, index: index);
  }

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  // アプリを閉じたときに通知パネルに残らないようにする
  @override
  Future<void> onTaskRemoved() {
    _player.dispose();
    return super.onTaskRemoved();
  }
}

// （下ほど新しいコメント）
// プレイリストが空のとき.playするとプレイリストに追加されるまで待つモードになる。アプリの外からは再生中として扱われるので待ちかねてYouTube見始めると追加しても鳴り始めない.
