import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_sound/flutter_sound.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../audio_query_type/audio_query_type.dart';
import '../function.dart';
import '../text_dictionary_editor.dart';
import '../voicevox_controller.dart';
import 'audio_handler.dart';
import 'chunk_duration_preference.dart';

/// シークバーが動かない: デバッグモードだと再生位置の取得が1曲目しか正常に動かない。flutter run --releaseだと取得までは正しく動くつもりでいる
class MessageSynthesizer {
  MessageSynthesizer({
    required this.updateMessageToSent,
    required this.updateMessageToError,
    required this.updateMessageToSeen,
    required this.voicevoxInstance,
    required this.messages,
  }) {
    _initialize();
  }

  final void Function({required String id, required AudioQuery query}) updateMessageToSent;
  final void Function(String id) updateMessageToError;
  final void Function(String id) updateMessageToSeen;

  final VoicevoxFlutterController voicevoxInstance;
  final List<types.Message> messages;

  final _soundPlayer = FlutterSoundPlayer();
  StreamSubscription<PlaybackDisposition>? _progressSubscription;

  /// 曲情報や再生位置をOSに伝えて通知パネルに再生コントローラーを表示させる
  late MyAudioHandler _audioHandler;

  bool _isDisposed = false;

  /// 再生完了を待機するためのCompleter. シークや別のメッセージの読み上げをしたいときには.completeにして生成を強制停止させる
  Completer<void> _playCompleter = Completer()..complete;

  /// 現在合成・再生中のメッセージID。nullにするとスキップ/巻き戻しができなくなる
  String? _currentMessageId;

  /// 次に生成するメッセージIDを入れて予約する
  String? _nextMessageId;
  Duration _nextSeekOffset = Duration.zero;

  /// .startPlayerFromStream では .resumePlayer ができず無音になる。
  /// WorkAround: 常に位置をここにコピーしておいて再開時にはその地点からシークしたことにする
  Duration _playbackPosition = Duration.zero;

  void _initialize() async {
    _audioHandler = await initAudioService();
    _audioHandler.onPlayPressed = _resume;
    _audioHandler.onPausePressed = _pause;
    _audioHandler.onSeeked = _seek;
    _audioHandler.onSkipToNextPressed = _skipToNext;
    _audioHandler.onSkipToPreviousPressed = _skipToPrevious;
    _audioHandler.onStopPressed = _stop;
    _audioHandler.onTaskRemovedCallback = dispose;

    unawaited(_mainLoop());
  }

  /// 生成するメッセージを決める
  Future<void> _mainLoop() async {
    while (!_isDisposed) {
      // これから生成するメッセージIDとシークオフセットを決める
      final String targetMessageId;
      final Duration targetSeekOffset;

      if (_nextMessageId != null) {
        // 次に生成するものが決まっていればそれにする
        targetMessageId = _nextMessageId!;
        targetSeekOffset = _nextSeekOffset;
        _nextMessageId = null; // 無限ループ防止
        _nextSeekOffset = Duration.zero;
      } else {
        // 決まっていなければチャット画面での上から順（リストの末尾から[0]方向）に未合成メッセージを探す
        final sendingMessageIndex = messages.lastIndexWhere((element) => element.status == types.Status.sending);
        if (sendingMessageIndex != -1) {
          targetMessageId = messages[sendingMessageIndex].id;
          targetSeekOffset = Duration.zero;
        } else {
          // それも見つからなかったら新着メッセージが来るまで無限ループする
          await Future.delayed(Duration(seconds: 1));
          continue;
        }
      }

      _currentMessageId = targetMessageId;

      final targetMessageIndex = messages.indexWhere((element) => element.id == targetMessageId);
      if (targetMessageIndex == -1) {
        print('😇生成キャンセルしてからここに来るまでにメッセージが削除されたパターン');
        continue;
      }

      final targetMessage = messages[targetMessageIndex];

      if (targetMessage is! types.TextMessage) {
        // 画像メッセージなどのときは生成できないので生成したことにしてスキップする
        updateMessageToSeen(targetMessageId);
        continue;
      }

      await _synthesisTextMessage(message: targetMessage, seekOffset: targetSeekOffset);
    }
  }

  /// 生成だけを担当し、次のメッセージが…とかには関与しない
  Future<void> _synthesisTextMessage({required types.TextMessage message, required Duration seekOffset}) async {
    _playCompleter = Completer<void>(); // AudioQuery取得中のキャンセルにも対応できるようにこの位置

    final targetId = message.id;
    final styleId = message.author.updatedAt ?? 3;

    // AudioQueryの取得または生成
    var audioQuery = extractAudioQuery(message: message);

    if (audioQuery == null) {
      final serif = await convertTextToSerif(message.text); // 読み方辞書を適用する.
      audioQuery = await voicevoxInstance.textToAudioQuery(text: serif, styleId: styleId);
    }

    if (audioQuery == null) {
      updateMessageToError(targetId);
      return;
    }

    final totalDuration = await voicevoxInstance.audioQueryToAudioDuration(audioQuery: audioQuery);

    // すでにキャンセルされていたら通知パネルの曲情報を古い情報で更新しないように回避する
    if (_playCompleter.isCompleted == true) {
      return;
    }

    // 通知パネルの曲情報の更新
    await _audioHandler.setMusicInfo(
      id: targetId,
      textForDisplay: message.text,
      styleId: styleId,
      duration: totalDuration,
      artist: '${message.author.firstName}(${message.author.lastName})',
    );

    _audioHandler.setPosition(position: seekOffset, isPlaying: false, processingState: .buffering);

    // チャンクサイズの設定値を読み込む
    final chunkDuration = await loadChunkDurationSetting();

    // 音声合成PCMストリームの取得
    final stream = await voicevoxInstance.audioQueryToPCMStream(
      audioQuery: audioQuery,
      styleId: styleId,
      start: seekOffset,
      chunkDuration: chunkDuration,
    );

    if (stream == null) {
      updateMessageToError(targetId);
      return;
    }

    // キャッシュ保存のためにここにチャンクを貯める
    final chunksHolder = BytesBuilder(copy: false);

    var isFirstChunk = true;

    // ストリームの購読開始
    try {
      await for (final chunk in stream) {
        /// キャンセルを検出する
        if (_playCompleter.isCompleted == true) {
          return;
        }

        if (isFirstChunk) {
          isFirstChunk = false;

          if (!_soundPlayer.isOpen()) {
            await _soundPlayer.openPlayer();
          }

          await _subscribePlayerState(totalDuration: totalDuration, startOffset: seekOffset);

          await _soundPlayer.startPlayerFromStream(
            codec: Codec.pcm16,
            numChannels: 1,
            sampleRate: 24000,
            bufferSize: 1024,
            interleaved: true,
          );
        }

        // プレーヤーにチャンクを流し込む
        _soundPlayer.uint8ListSink?.add(chunk);

        // チャンクを貯めとく
        chunksHolder.add(chunk);
      }
    } catch (error) {
      await Fluttertoast.showToast(msg: '生成エラー: $error');
      updateMessageToError(message.id);
      return;
    }

    // 途中でキャンセルされていない場合は生成が完了したのでステータスをsentに更新してもらう
    if (_playCompleter.isCompleted == false) {
      updateMessageToSent(id: targetId, query: audioQuery);
    }

    // 先頭から生成して途中でキャンセルされていない場合は音声全体の生成が完了したということなのでWAVキャッシュを保存する
    if (seekOffset == Duration.zero && _playCompleter.isCompleted == false) {
      unawaited(savePcmChunksAsWavCache(audioQuery: audioQuery, pcmChunks: chunksHolder));
    }

    // 再生完了もしくは再生のキャンセルを待機する
    // print('👻待機開始');
    await _playCompleter.future; // この待機処理を移動させる場合は早期return時のデッドロックを考慮すること
    // print('👻再生完了！');
  }

  /// チャンクの追加が終わった後も動いてプレーヤーが再生完了するまで監視する
  Future<void> _subscribePlayerState({required Duration startOffset, required Duration totalDuration}) async {
    // 既存の購読があればキャンセルして再登録
    await _progressSubscription?.cancel();

    // 一度.stopPlayerすると再生開始の直前に毎回いるらしい
    await _soundPlayer.setSubscriptionDuration(const Duration(milliseconds: 50));

    _progressSubscription = _soundPlayer.onProgress?.listen((event) async {
      // print('👻位置は${event.duration}');

      // キャンセルのときは即終了する
      if (_playCompleter.isCompleted) {
        return;
      }

      final currentPosition = startOffset + event.position;
      _audioHandler.setPosition(position: currentPosition, isPlaying: _soundPlayer.isPlaying, processingState: .ready);
      _playbackPosition = currentPosition;

      if (currentPosition >= totalDuration) {
        await _soundPlayer.stopPlayer();
        _audioHandler.setPlayingOrNot(false);

        // 再生完了を通知する
        if (!_playCompleter.isCompleted) {
          _playCompleter.complete();
        }
      }
    });
  }

  /// ファストパス。現在の生成/再生を中断して優先的に生成する
  Future<void> interruptSynthesize({required String messageId}) async {
    if (_currentMessageId == messageId || _nextMessageId == messageId) return; // 連打を無視する

    final index = messages.indexWhere((element) => element.id == messageId);
    if (index == -1) return;

    final message = messages[index];
    if (message is! types.TextMessage) return;

    _audioHandler.setPosition(position: Duration.zero, isPlaying: false, processingState: .buffering);

    await _audioHandler.setMusicInfo(
      id: message.id,
      textForDisplay: message.text,
      styleId: message.author.updatedAt ?? 3,
      artist: '${message.author.firstName}(${message.author.lastName})',
    );

    await _soundPlayer.stopPlayer();

    _nextMessageId = messageId;
    _nextSeekOffset = Duration.zero;

    // 進行中の生成もしくは再生をキャンセルする
    if (!_playCompleter.isCompleted) {
      _playCompleter.complete();
    }
  }

  /// 一時停止
  Future<void> _pause() async {
    await _soundPlayer.stopPlayer();
    _audioHandler.setPlayingOrNot(false);
  }

  /// 再生の再開
  Future<void> _resume() async {
    await _seek(_playbackPosition);
  }

  /// シーク
  Future<void> _seek(Duration seekTo) async {
    await _soundPlayer.stopPlayer();
    _audioHandler.setPosition(position: seekTo, isPlaying: false, processingState: .buffering);

    // 次の生成を予約する
    if (_currentMessageId == null) return;
    _nextMessageId = _currentMessageId;
    _nextSeekOffset = seekTo;

    // 進行中の生成もしくは再生をキャンセルする
    if (!_playCompleter.isCompleted) {
      _playCompleter.complete();
    }
  }

  /// スキップ
  Future<void> _skipToNext() async {
    if (_currentMessageId == null) return;

    // スキップされたメッセージを seen に更新する
    updateMessageToSeen(_currentMessageId!);

    final currentMessageIndex = messages.indexWhere((element) => element.id == _currentMessageId);
    if (currentMessageIndex == -1 || currentMessageIndex == 0) return; // 一番最後に投稿されたメッセージは[0]。それ以上スキップできない

    // 画像メッセージからは生成できないのでTextMessageを探していく
    final searchRangeMessages = messages.sublist(0, currentMessageIndex).reversed.toList();

    types.TextMessage? nextMessage;

    for (final eachMessage in searchRangeMessages) {
      if (eachMessage is types.TextMessage) {
        nextMessage = eachMessage;
        break;
      } else {
        updateMessageToSeen(eachMessage.id);
      }
    }

    if (nextMessage == null) {
      return; // スキップ先がやっぱり見つからなかった
    }

    await _soundPlayer.stopPlayer();
    _audioHandler.setPosition(position: Duration.zero, isPlaying: false, processingState: .buffering);

    await _audioHandler.setMusicInfo(
      id: nextMessage.id,
      textForDisplay: nextMessage.text,
      styleId: nextMessage.author.updatedAt ?? 3,
      artist: '${nextMessage.author.firstName}(${nextMessage.author.lastName})',
    );

    _nextMessageId = nextMessage.id;
    _nextSeekOffset = Duration.zero;

    if (!_playCompleter.isCompleted) {
      _playCompleter.complete();
    }
  }

  /// 前のメッセージへ
  Future<void> _skipToPrevious() async {
    if (_currentMessageId == null) return;

    final currentIndex = messages.indexWhere((m) => m.id == _currentMessageId);

    if (currentIndex == -1) {
      return;
    }

    // これ以上巻き戻せないときは先頭にシークする
    if (currentIndex == messages.length - 1) {
      await _seek(Duration.zero);
      return;
    }

    // 画像メッセージからは生成できないのでTextMessageを探していく
    final searchRangeMessages = messages.sublist(currentIndex + 1, messages.length);

    types.TextMessage? prevMessage;

    for (final eachMessage in searchRangeMessages) {
      if (eachMessage is types.TextMessage) {
        prevMessage = eachMessage;
        break;
      } else {
        updateMessageToSeen(eachMessage.id);
      }
    }

    if (prevMessage == null) {
      return; // 行き先がやっぱ見つからなかった
    }

    await _soundPlayer.stopPlayer();
    _audioHandler.setPosition(position: Duration.zero, isPlaying: false, processingState: .buffering);

    await _audioHandler.setMusicInfo(
      id: prevMessage.id,
      textForDisplay: prevMessage.text,
      styleId: prevMessage.author.updatedAt ?? 3,
      artist: '${prevMessage.author.firstName}(${prevMessage.author.lastName})',
    );

    _nextMessageId = prevMessage.id;
    _nextSeekOffset = Duration.zero;

    if (!_playCompleter.isCompleted) {
      _playCompleter.complete();
    }
  }

  void _stop() {
    _soundPlayer.stopPlayer();
    _audioHandler.setIdle();
  }

  Future<void> dispose() async {
    await _progressSubscription?.cancel();
    if (!_playCompleter.isCompleted) _playCompleter.complete();
    if (_soundPlayer.isOpen()) {
      await _soundPlayer.closePlayer();
    }
    _isDisposed = true;
  }
}
