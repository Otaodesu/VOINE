import 'dart:async';

import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:just_audio/just_audio.dart';

import 'function.dart';
import 'voicevox_controller.dart' show tryToFindWavCache;

/// ふきだしをタップしたときの生成済みキャッシュからの再再生と連続再生を制御するクラス
class ChatMessageReplayer {
  ChatMessageReplayer({required this.returnBorrowedMessage});

  /// 連続再生時のふきだし非表示/再表示を「メッセージをこのクラスに貸す/UIに再表示するタイミングで返してもらう」というやり取りで表現してみた
  final Function(types.Message) returnBorrowedMessage; // コールバックで返却する
  final List<types.Message> _holdingMessages = []; // mainの_messagesと同じ順番、つまり末尾から再生、返却する

  final _player = AudioPlayer();

  /// メッセージ単発を再生するメソッド。再生できたらtrueを返す。willWaitで再生完了まで待つ。
  Future<bool> replayFromMessage(types.TextMessage message, {required bool willWait}) async {
    final audioQuery = extractAudioQuery(message: message);
    if (audioQuery == null) {
      print('audioQueryがないのでまだ合成していないようです。現場からは以上です。');
      return false;
    }
    final wavCache = await tryToFindWavCache(audioQuery);

    if (wavCache == null) {
      return false;
    }

    try {
      await _player.setAudioSource(AudioSource.file(wavCache.path)); // 『[flutter]just_audioで音を再生する』.

      if (willWait) {
        await _player.play();
        await _player.pause(); // 連続再生のために必要
      } else {
        unawaited(_player.play()); // 再生完了まで待たない。
      }
    } catch (e) {
      print('キャッチ！🤗$eとのことです。現場からは以上です。');
    }

    return true;
  }

  /// メッセージを連続再生するメソッド。再生開始のタイミングにコールバックで返却する。連打非対応だけどexceptionにはならないのであえて制限していない。あえて。
  Future<void> replayFromMessages(List<types.Message> messages) async {
    var wasToastShown = false; // WAVが再生できなかったとき、1回だけトーストを表示するためのフラグ

    print('😸${messages.length}件のメッセージ、しかと受け取りました');
    _holdingMessages.addAll(messages);

    while (_holdingMessages.isNotEmpty) {
      final targetMessage = _holdingMessages.last;
      _holdingMessages.removeLast();
      print('😹メッセージID: ${targetMessage.id}をお返しします…！');
      returnBorrowedMessage(targetMessage);

      if (targetMessage is types.TextMessage) {
        final isStillPlayable = await replayFromMessage(targetMessage, willWait: true);
        // ↕️時間経過あり
        if (!isStillPlayable && !wasToastShown) {
          await Fluttertoast.showToast(msg: '🔰ふきだしをタップして音声合成してください');
          wasToastShown = true;
        }
      } else {
        await Future.delayed(const Duration(milliseconds: 1000)); // 演出。ImageMessageと次のセリフに間を設ける
      }
    }
  }

  /// すべてストップするメソッド.
  void stop() {
    _player.stop();

    // 借りたメッセージをすべて返却する
    while (_holdingMessages.isNotEmpty) {
      print('😹メッセージID: ${_holdingMessages.last.id}をお返しします…！');
      returnBorrowedMessage(_holdingMessages.last); // 再生中に.stopによって空になっているかもしれないので注意
      _holdingMessages.removeLast();
    }
  }
}
