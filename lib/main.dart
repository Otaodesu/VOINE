import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mime/mime.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'audio_query_editor/audio_query_editor.dart';
import 'audio_query_editor/entrance_snackbar.dart';
import 'audio_query_type/audio_query_type.dart';
import 'character_select_sheet/character_select_sheet.dart';
import 'chat_page_components/app_bar_for_chat.dart';
import 'chat_page_components/hamburger_menu_for_chat.dart';
import 'chat_page_components/image_message_long_press_dialog.dart';
import 'chat_page_components/message_rewrite_dialog.dart';
import 'chat_page_components/text_message_long_press_dialog.dart';
import 'common_components/alternate_of_kakidashi.dart';
import 'common_components/text_editing_dialog.dart';
import 'const/app_theme.dart';
import 'function.dart';
import 'message_synthesizer/message_synthesizer.dart'; // これで自作のファイルを行き来できるみたい.
import 'replayer.dart';
import 'text_dictionary_editor.dart';
import 'voicevox_controller.dart';
import 'vvm_downloader/confirmation_dialog.dart';

// 真っ赤ならターミナルでflutter pub get.

void main() {
  // 日本時間を適用して、それからMyAppウィジェットを起動しにいく.
  initializeDateFormatting().then((_) => runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    // 『【Flutter】Androidでフォントが中華フォントになってしまう問題の原因と解決方法』
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('ja', 'JP')],
    theme: zundaGreenTheme,
    home: const ChatPage(),
  );
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with WidgetsBindingObserver {
  List<types.Message> _messages = [];

  // 誰が投稿するのかはこの変数で決まる.
  var _user = const types.User(
    id: '388f246b-8c41-4ac1-8e2d-5d79f3ff56d9',
    firstName: 'ずんだもん', // デフォルトスピーカー
    lastName: 'ノーマル', // デフォルトスタイル
    updatedAt: 3, // これがstyleId😫 スタイル違いも右に表示するにはこれしかなかったんだ…！.
  );

  late final VoicevoxFlutterController _voicevoxInstance;

  late final SynthesizerForChat _synthesizerChan; // 音声合成を担当するシンセサイザーちゃん爆誕。
  late final ChatMessageReplayer _playerKun; // 再再生を担当するプレーヤーくん。あとで初期化する。

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() async {
    final loadedMessages = await loadDefaultMessagesOrResume();
    setState(() {
      _messages = loadedMessages;
    });

    WidgetsBinding.instance.addObserver(this); // didChangeAppLifecycleStateのために

    await FlutterDisplayMode.setHighRefreshRate(); // 一部の120fps対応スマホ(CMF Phone 1とか)で60fpsに固定されるバグを解消

    // VoicevoxFlutterControllerのインスタンスを作って_synthesizerChanに渡す
    _voicevoxInstance = VoicevoxFlutterController();
    _synthesizerChan = SynthesizerForChat(voicevoxInstance: _voicevoxInstance);

    _playerKun = ChatMessageReplayer(
      returnBorrowedMessage: (types.Message received) {
        print('😂メッセージID: ${received.id}、おかえり…！');
        _addMessage(received);

        // 安易な発想で実装: 左下の入力中の話者のアイコンも自動的に切り替わったら素敵でしょう？
        if (received.author.imageUrl != null && received.author.id == _user.id) {
          final updatedUser = (_user).copyWith(imageUrl: received.author.imageUrl);
          setState(() {
            _user = updatedUser;
          });
        }
      },
    );

    _sequentialSynthesizeDaemon(); // Draemonではない.
  }

  // クルクルが表示されているmessageを常時探して見つけ次第音声合成する。
  void _sequentialSynthesizeDaemon() async {
    while (true) {
      // 表示上の上から順に探す。BSはBeforeSynthesize🙄
      final indexBS = _messages.lastIndexWhere(((element) => element.status == types.Status.sending));

      if (indexBS == -1) {
        await Future.delayed(const Duration(seconds: 1));
        continue; // 無限ループしてチェックを続ける
      }

      final targetMessageBS = _messages[indexBS];

      // types.ImageMessageなどからは音声合成できないので、.seenに書き換えて処理したことにする。禍根: 勝手にseenになってしまう！
      if (targetMessageBS is! types.TextMessage) {
        final updatedMessage = (targetMessageBS).copyWith(status: types.Status.seen);
        setState(() {
          _messages[indexBS] = updatedMessage;
        });
        print('👺音声合成デーモンが${targetMessageBS.toString()}を勝手にseenにしました！');
        continue;
      }

      final targetMessageId = _messages[indexBS].id; // 音声合成している隙にメッセージのindexが変わるかもしれないのでmessageIDで追尾する

      final AudioQuery? audioQuery; // 音声合成できなかった場合はnullにする

      // メッセージにAudioQueryがすでに格納されている場合はそれを使って生成する
      final existingQuery = extractAudioQuery(message: targetMessageBS);
      if (existingQuery is AudioQuery) {
        final isSuccess = await _synthesizerChan.synthesizeFromAudioQuery(
          audioQuery: existingQuery,
          speakerId: targetMessageBS.author.updatedAt ?? 3,
          textForDisplay: targetMessageBS.text,
        );

        if (isSuccess) {
          audioQuery = existingQuery;
        } else {
          audioQuery = null;
        }
      } else {
        audioQuery = await _synthesizerChan.synthesizeFromText(
          text: targetMessageBS.text,
          speakerId: targetMessageBS.author.updatedAt ?? 3,
        );
      }

      // ↕音声合成完了までの時間経過あり.

      // 結果を反映させていく
      final indexAS = _messages.indexWhere((element) => element.id == targetMessageId); // AfterSynthesize.
      if (indexAS == -1) {
        print('🤯メッセージが…なくなってる！');
        continue;
      }

      final types.Message updatedMessage;

      if (audioQuery is AudioQuery) {
        final querySavedMessage = injectAudioQuery(message: _messages[indexAS], audioQuery: audioQuery);
        updatedMessage = (querySavedMessage).copyWith(status: types.Status.sent);
      } else {
        // 改造時にチェック: existingQueryの音声合成に失敗したとき、それが失われないようにする
        updatedMessage = (_messages[indexAS]).copyWith(status: types.Status.error);
      }

      setState(() {
        _messages[indexAS] = updatedMessage;
      });

      if (audioQuery == null) {
        // 音声合成に失敗したということは音声モデルが未ダウンロードということなので、ダウンロード画面に誘導するSnackBarを表示する
        _showVvmDownloadRecommendationSnackBar(styleId: targetMessageBS.author.updatedAt ?? 3);
      }
    }
  }

  void _showVvmDownloadRecommendationSnackBar({required int styleId}) {
    // ダウンロードするダイアログを表示する関数を準備しておく
    Future<void> showVvmDownloader() async {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      await showDialog(
        context: context,
        builder: (BuildContext context) {
          return DownloadConfirmationDialog(styleId: styleId);
        },
      );
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar(); // 表示中のSnackBarをいったん閉じて…
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('音声モデルが必要です'),
            TextButton(
              onPressed: showVvmDownloader,
              child: Text('ダウンロードする', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // didChangeAppLifecycleStateのため
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('🤖ライフサイクル: $state');
    if (state == AppLifecycleState.inactive) {
      // 次回起動時につづきから編集（レジューム）できるようにオートセーブする
      // .pausedや.detachedはタスクビューから終了させたとき発動しなかったので.inactiveにした
      saveMessagesForResume(_messages);
    }
  }

  void _addMessage(types.Message message) {
    setState(() {
      _messages.insert(0, message);
    });
  }

  // 画面左下の添付ボタンで動き出す関数.
  void _handleAttachmentPressed() {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) => CharacterSelectSheet(
        onAttachPhotoPressed: _handleImageSelection,
        onAttachFilePressed: _handleFileSelection,
        onCharacterPressed: (types.User selectedSpeaker) {
          _handleCharacterSelection(whoAmI: selectedSpeaker);
        },
      ),
    );
  }

  void _handleFileSelection() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);

    if (result != null && result.files.single.path != null) {
      final message = types.FileMessage(
        author: _user,
        createdAt: 0,
        id: const Uuid().v4(),
        mimeType: lookupMimeType(result.files.single.path!),
        name: result.files.single.name,
        size: result.files.single.size,
        uri: result.files.single.path!,
      );

      _addMessage(message);
    }
  }

  void _handleImageSelection() async {
    final result = await ImagePicker().pickImage(imageQuality: 70, maxWidth: 1440, source: ImageSource.gallery);

    if (result != null) {
      final bytes = await result.readAsBytes();
      final image = await decodeImageFromList(bytes);

      final message = types.ImageMessage(
        author: _user,
        createdAt: 0,
        height: image.height.toDouble(),
        id: const Uuid().v4(),
        name: result.name,
        size: bytes.length,
        uri: result.path,
        width: image.width.toDouble(),
      );

      _addMessage(message);
    }
  }

  // キャラ選択から選んだとき呼び出す関数.
  void _handleCharacterSelection({required types.User whoAmI}) async {
    setState(() {
      _user = whoAmI;
    });
    print('ユーザーID${_user.id}、話者ID${_user.updatedAt}の姓${_user.firstName}名${_user.lastName}さんになりました');
  }

  // AudioQuery編集UIを表示してフィードバックをハンドリングする関数をまとめた関数
  void _letsStartAudioQueryEditor(String targetMessageId) async {
    // _messagesから編集対象のAudioQueryとstyleIDを取り出す
    final targetMessageIndex = _messages.indexWhere((element) => element.id == targetMessageId);
    if (targetMessageIndex == -1) {
      return;
    }
    final targetMessage = _messages[targetMessageIndex];

    final styleId = targetMessage.author.updatedAt;
    if (styleId == null) {
      print('🫥誰かわかりませんでした');
      return;
    }

    final initialAudioQuery = extractAudioQuery(message: targetMessage);
    if (initialAudioQuery == null) {
      print('🫥AudioQueryがありませんでした');
      return;
    }

    // 編集したAudioQueryを反映する関数を準備しておく
    void handleFeedbackWhenDisposed(AudioQuery editedAudioQuery) {
      if (editedAudioQuery == initialAudioQuery) {
        print('😑変更がなかったのでそっとじします');
        return;
      }

      final feedbackMessageIndex = _messages.indexWhere((element) => element.id == targetMessageId);
      if (feedbackMessageIndex == -1) {
        print('🥲反映先のメッセージがなくなってます');
        return;
      }

      final querySavedMessage = injectAudioQuery(
        message: _messages[feedbackMessageIndex],
        audioQuery: editedAudioQuery,
      );
      final updatedMessage = querySavedMessage.copyWith(status: types.Status.sending);

      // ModalBottomSheetが閉じていく最中にsetStateするとぶっ壊れるため待つ
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _messages[feedbackMessageIndex] = updatedMessage;
        });
      });

      print('😚AudioQueryが編集できました！やったね！');
    }

    // 編集UIを表示する関数を準備しておく
    void showEditSheetByEnum(EditSheetPageEnum initialPageIndex) {
      showModalBottomSheet(
        isScrollControlled: true,
        constraints: BoxConstraints(maxWidth: double.infinity), // 横画面でも画面いっぱいに広げる
        context: context,
        builder: (BuildContext context) => AudioQueryEditor(
          initialPageIndex: initialPageIndex,
          initialAudioQuery: initialAudioQuery,
          onFeedbackWhenDispose: handleFeedbackWhenDisposed,
          voicevoxInstance: _voicevoxInstance,
          styleId: styleId,
          onPreviewStarted: () {
            _playerKun.stop();
          },
        ),
      );
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar(); // 表示中のSnackBarをいったん閉じて…
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: EditorEntranceBar(onSnackBarButtonPressed: showEditSheetByEnum),
        padding: EdgeInsets.all(0),
      ),
    ); // AudioQuery編集UIへの入口となるSnackBarを表示する
  }

  void _handleMessageTap(BuildContext _, types.Message message) async {
    if (message is types.FileMessage) {
      var localPath = message.uri;

      if (message.uri.startsWith('http')) {
        try {
          final index = _messages.indexWhere((element) => element.id == message.id); // Idからメッセージの位置を逆引きしてる.
          final updatedMessage = (_messages[index] as types.FileMessage).copyWith(
            isLoading: true,
          ); // 特定のプロパティだけ上書きしつつコピーしてる.

          setState(() {
            _messages[index] = updatedMessage; // これできるのかよ！🤯コロンブスの卵というかなんというか.
          });

          final client = http.Client();
          final request = await client.get(Uri.parse(message.uri));
          final bytes = request.bodyBytes;
          final documentsDir = (await getApplicationDocumentsDirectory()).path;
          localPath = '$documentsDir/${message.name}';

          if (!File(localPath).existsSync()) {
            final file = File(localPath);
            await file.writeAsBytes(bytes);
          }
        } finally {
          final index = _messages.indexWhere((element) => element.id == message.id);
          final updatedMessage = (_messages[index] as types.FileMessage).copyWith(isLoading: null);

          setState(() {
            _messages[index] = updatedMessage;
          });
        }
      }
      await OpenFilex.open(localPath);
    } else if (message is types.TextMessage) {
      print('ふきだしタップを検出。メッセージIDは${message.id}。再再生してみます！');
      _letsStartAudioQueryEditor(message.id);
      final isWavStillPlayable = await _playerKun.replayFromMessage(message, willWait: false); // 再生してみて成否を取得.
      if (!isWavStillPlayable) {
        if (message.status == types.Status.sending) {
          await Fluttertoast.showToast(msg: 'まだ合成中です🤔');
        } else {
          // 再合成するためにsendingのマークをつけてdaemonに見つけてもらう
          final updatedMessage = (message).copyWith(status: types.Status.sending);
          final index = _messages.indexWhere(((element) => element.id == message.id));
          if (index == -1) {
            return;
          }
          setState(() {
            _messages[index] = updatedMessage;
          });
        }
      }
    }
  }

  /// ふきだしをダブルタップしたときここが発動
  void _handleMessageDoubleTap(BuildContext _, types.Message message) async {
    if (message is! types.TextMessage) {
      return;
    }
    await Future.delayed(Duration(milliseconds: 100)); // 演出。ダイアログの表示が高速すぎてなんか違和感があったため
    // ignore: use_build_context_synchronously
    final result = await showMessageRewriteDialog(initialText: message.text, context: context); // ↕時間経過あり
    if (result == '' || result == message.text) {
      return;
    }
    final updatedMessage = message.copyWith(
      text: result,
      id: const Uuid().v4(),
      status: types.Status.sending,
      metadata: removeAudioQueryFromMetadata(message.metadata),
    );
    final index = _messages.indexWhere((element) => element.id == message.id);
    setState(() {
      _messages[index] = updatedMessage; // 見ての通り自動分割してない
    });
  }

  // ふきだしを長押ししたときここが発動.
  void _handleMessageLongPress(BuildContext _, types.Message message) {
    print('メッセージ${message.id}が長押しされたのを検出しました😎型は${message.runtimeType}です');

    if (message is types.TextMessage) {
      showDialog<String>(
        context: context,
        builder: (_) => TextMessageLongPressDialog(
          // ↕操作するまで時間経過あり。この隙にmessageが書き換わってる可能性（合成完了時など）があるのでUUIDを渡す.
          onAddMessageBelowPressed: () => _addMessageBelow(message.id),
          onChangeSpeakerPressed: () => _changeSpeaker(message.id, _user),
          onDeleteMessagePressed: () => _deleteMessage(message.id),
          onPlayAllBelow: () => _playAllBelow(message.id),
          onSynthesizeAllBelow: () => _synthesizeAllBelow(message.id),
          onMoveMessageUpPressed: () => _moveMessageUp(message.id),
          onMoveMessageDownPressed: () => _moveMessageDown(message.id),
          onChangeIconPressed: () => _changeIcon(message.id),
          onCopyMessagePressed: () => _copyMessageToClipboard(message.id),
          onPasteMessagePressed: () => _pasteMessageFromClipboard(message.id),
        ),
      );
    } else if (message is types.ImageMessage) {
      showDialog<String>(
        context: context,
        builder: (_) => ImageMessageLongPressDialog(
          // ↕操作するまで時間経過あり。この隙にmessageが書き換わってる可能性（合成完了時など）があるのでUUIDを渡す.
          onAddMessageBelowPressed: () => _addMessageBelow(message.id),
          onChangeSpeakerPressed: () => _changeSpeaker(message.id, _user),
          onDeleteMessagePressed: () => _deleteMessage(message.id),
          onPlayAllBelow: () => _playAllBelow(message.id),
          onMoveMessageUpPressed: () => _moveMessageUp(message.id),
          onMoveMessageDownPressed: () => _moveMessageDown(message.id),
          onChangeIconPressed: () => _changeIcon(message.id),
          onCopyMessagePressed: () => _copyMessageToClipboard(message.id),
          onPasteMessagePressed: () => _pasteMessageFromClipboard(message.id),
        ),
      );
    }
  }

  void _deleteMessage(String messageId) {
    final index = _messages.indexWhere((element) => element.id == messageId);
    setState(() {
      _messages.removeAt(index);
    });
    print('$messageIdを削除しました👻');
  }

  void _moveMessageUp(String messageId) {
    final index = _messages.indexWhere((element) => element.id == messageId);
    if (index + 1 == _messages.length) {
      Fluttertoast.showToast(msg: 'いじわるはやめろなのだ😫');
      return;
    }
    final temp = _messages[index];
    final updatedMessages = _messages;
    updatedMessages[index] = updatedMessages[index + 1];
    updatedMessages[index + 1] = temp;
    setState(() {
      _messages = updatedMessages;
    }); // 結構ボリュームフルになったぞ.
  }

  void _moveMessageDown(String messageId) {
    final index = _messages.indexWhere((element) => element.id == messageId);
    if (index == 0) {
      Fluttertoast.showToast(msg: 'いじわるはやめろなのだ😫');
      return;
    }
    final temp = _messages[index];
    final updatedMessages = _messages;
    updatedMessages[index] = updatedMessages[index - 1];
    updatedMessages[index - 1] = temp;
    setState(() {
      _messages = updatedMessages;
    }); // リスト上を指でスワイプして並べ替えできるUIがほしいよね？それめっちゃわかる😫.
  }

  void _synthesizeAllBelow(String messageId) {
    final index = _messages.indexWhere((element) => element.id == messageId);
    for (var i = index; i >= 0; i--) {
      if (_messages[i] is types.TextMessage) {
        // 再合成するためにsendingにしてデーモンに見つけてもらう
        final updatedMessage = (_messages[i]).copyWith(status: types.Status.sending);
        setState(() {
          _messages[i] = updatedMessage;
        });
      }
    }
  }

  Future<void> _playAllBelow(String messageId) async {
    final index = _messages.indexWhere((element) => element.id == messageId);
    final messagesToLend = _messages.getRange(0, index + 1).toList();
    print('🤯playerくんに一部貸すので_messagesを消します！');
    setState(() {
      _messages.removeRange(0, index + 1);
    });
    await Future.delayed(const Duration(seconds: 1)); // 演出
    await _playerKun.replayFromMessages(messagesToLend);
    // 改造したら_startPlayAll()も揃えること。もしくはここへリレーさせる？
  }

  void _changeSpeaker(String messageId, types.User afterActor) {
    final index = _messages.indexWhere((element) => element.id == messageId);
    final updatedMessage = (_messages[index]).copyWith(
      id: const Uuid().v4(),
      author: afterActor,
      status: types.Status.sending,
      metadata: removeAudioQueryFromMetadata(
        _messages[index].metadata,
      ), // audioQueryは引き継がない。キャッシュにより変更前の音声が再生されてしまうため😨
    );
    setState(() {
      _messages[index] = updatedMessage;
    });
  }

  /// メッセージのユーザーアイコンを変更する
  Future<void> _changeIcon(String messageId) async {
    final savedImage = await pickUserIcon();
    if (savedImage == null) {
      return;
    }

    final index = _messages.indexWhere((element) => element.id == messageId);
    if (index == -1) {
      return;
    }
    final updatedUser = (_messages[index].author).copyWith(imageUrl: savedImage.path);
    final updatedMessage = (_messages[index]).copyWith(author: updatedUser);
    setState(() {
      _messages[index] = updatedMessage;
    });
  }

  /// メッセージ単体のJSONをクリップボードにコピーする
  void _copyMessageToClipboard(String messageId) {
    copyMessageToClipboard(messages: _messages, messageId: messageId);
  }

  /// クリップボードにあるList(types.Message)のJSONを指定した[messageId]の下に展開する
  Future<void> _pasteMessageFromClipboard(String messageId) async {
    final updatedMessages = await pasteMessageFromClipboard(messages: _messages, messageId: messageId);
    setState(() {
      _messages = updatedMessages;
    });
  }

  void _handlePreviewDataFetched(types.TextMessage message, types.PreviewData previewData) {
    final index = _messages.indexWhere((element) => element.id == message.id);
    final updatedMessage = (_messages[index] as types.TextMessage).copyWith(previewData: previewData);

    setState(() {
      _messages[index] = updatedMessage;
    });
  }

  void _addMessageBelow(String messageId) async {
    final inputtedText = await showEditingDialog(context, '${_user.firstName}（${_user.lastName}）');
    // ↕時間経過あり.
    final index = _messages.indexWhere((element) => element.id == messageId);
    if (inputtedText == null || index == -1) {
      await Fluttertoast.showToast(msg: 'ぬるぽ');
      return;
    }

    final splitTexts = await splitTextIfLong(inputtedText);
    for (var pickedText in splitTexts) {
      final textMessage = types.TextMessage(
        author: _user,
        createdAt: 0,
        id: const Uuid().v4(),
        text: pickedText,
        status: types.Status.sending,
      );
      setState(() {
        _messages.insert(index, textMessage);
      });
    }
  }

  // 送信ボタン押すときここが動く.
  void _handleSendPressed(types.PartialText message) async {
    final splitTexts = await splitTextIfLong(message.text); // もともとPartialText.text以外投稿に反映されてないからいいよね😚.
    for (var pickedText in splitTexts) {
      final textMessage = types.TextMessage(
        author: _user,
        createdAt: 0, // nullだとふきだし同士が連結されない。millisecondsSinceEpochを入れるとdate headerが表示される。ということなので…
        id: const Uuid().v4(),
        text: pickedText,
        status: types.Status.sending,
      );
      _addMessage(textMessage); // 最新メッセージは[0]なのでこれでヨシ.
    }
  }

  // User型しか入ってこない。さあどうしよう.
  void _handleAvatarTap(types.User tappedUser) {
    print('$tappedUserのアイコンがタップされました');
    setState(() {
      _user = tappedUser;
    });
    // 期待するのは本家VOICEVOXと同じ動作。そんなんわかっとるわい🤧！.
    // でも直近に使ったスタイルをすぐ取り出せるから便利では？ほらほら.
  }

  // メッセージを空にする.
  void _deleteAllMessages() {
    setState(() {
      _messages = [];
    });
  }

  // プロジェクトのエクスポート.
  void _showProjectExportView() {
    final exportingText = jsonEncode(_messages);

    showDialog<String>(
      context: context,
      builder: (_) => AlternateOfKakidashi(
        whatYouWantShow: exportingText,
        whatYouWantSetTitle: 'はいっ、書き出した！🤔',
        whatWillFileExtensionBe: 'zrproj',
      ),
    );
    // 3MBを超えるような長大プロジェクトの書き出しには2sec～時間がかかる。jsonEncodeは120ms程度だったのでUI処理が大半を占めてそう
    // AlternateOfKakidashiでいきなり表示せず非同期にsetStateするようにすれば高速化するかも。statefulWidgetへの変更が必要なので他のUIを考えたほうが楽かも
  }

  // テキストとしてエクスポート.
  void _showTextExportView() {
    final exportingText = makeText(_messages);

    // ↓async関数にする場合if(mounted)が必要になるかも.
    showDialog<String>(
      context: context,
      builder: (_) => AlternateOfKakidashi(
        whatYouWantShow: exportingText,
        whatYouWantSetTitle: 'はいっ、書き出した！🤔',
        whatWillFileExtensionBe: 'txt',
      ),
    );
  }

  // プロジェクトのインポート。ノリで作ってしまったが絶対あぶない動き方。ヤバイ火遊び🎩🧢.
  void _letsImportProject() async {
    final whatYouInputted = await showEditingDialog(context, 'ずんだ');
    // ↕時間経過あり.
    final updatedMessages = combineMessagesFromJson(whatYouInputted, _messages);
    if (updatedMessages == _messages) {
      await Fluttertoast.showToast(msg: '😿これは.zrprojではありません！\n: $whatYouInputted');
      return;
    }
    setState(() {
      _messages = updatedMessages;
    });
    await Fluttertoast.showToast(msg: '😹インポートに成功しました！！！');
  }

  void _handleHamburgerPressed() {
    showDialog<String>(
      context: context,
      builder: (_) => HamburgerMenuForChat(
        onDeleteAllMessagesPressed: _deleteAllMessages,
        onExportProjectPressed: _showProjectExportView,
        onExportAsTextPressed: _showTextExportView,
        onImportProjectPressed: _letsImportProject,
        onEditTextDictionaryPressed: () => showDictionaryEditPage(context),
      ),
    );
  }

  /// 先頭から順番に再生する関数。改造したら_playAllBelowも揃えること。状態管理？😌そんなものはない.
  void _startPlayAll() async {
    final messagesToLend = _messages; // 些細な問題🙃: 再生中の変更が適用されない。合成完了とか.
    print('🤯playerくんに全部貸すので_messagesを空にします！'); // タイミングが前後すると消えることになる
    setState(() {
      _messages = [];
    });
    await Future.delayed(const Duration(seconds: 1)); // 演出
    await _playerKun.replayFromMessages(messagesToLend);
  }

  void _stopPlayAll() {
    _playerKun.stop(); // すぐさま止まります！.
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBarForChat(onPlayTap: _startPlayAll, onStopTap: _stopPlayAll, onHamburgerPress: _handleHamburgerPressed),
    body: Chat(
      messages: _messages,
      onAttachmentPressed: _handleAttachmentPressed,
      onMessageTap: _handleMessageTap,
      onMessageLongPress: _handleMessageLongPress,
      onMessageDoubleTap: _handleMessageDoubleTap,
      onAvatarTap: _handleAvatarTap,
      onSendPressed: _handleSendPressed,
      onPreviewDataFetched: _handlePreviewDataFetched,
      showUserAvatars: true,
      showUserNames: true,
      dateHeaderThreshold: 99999999,
      groupMessagesThreshold: 999999999,
      user: _user,
      theme: DefaultChatTheme(
        primaryColor: Colors.green.shade600,
        attachmentButtonMargin: EdgeInsets.fromLTRB(4, 0, 0, 0),
        attachmentButtonIcon: _user.imageUrl == null
            ? Icon(Icons.folder_open_outlined)
            : CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: FileImage(File(_user.imageUrl!)),
                radius: 24,
              ),
      ),
      l10n: ChatL10nEn(inputPlaceholder: '${_user.firstName}（${_user.lastName}）'),
    ),
  );
}

// UserAvatar（ユーザーアイコン）を大きくするにはflutter_chat_uiを改造する必要がある😇
// ステップ1: C:\Users\kiritan\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_chat_ui-1.6.15\lib\src\widgets\message\user_avatar.dart の radius: 16, を書き換える
// ステップ2: C:\Users\kiritan\AppData\Local\Pub\Cache\hosted\pub.dev\flutter_chat_ui-1.6.15\lib\src\widgets\message\message.dart の SizedBox(width: 40); を書き換える
// なにかの拍子にもとに戻るのでこの方法は避けたい… でもアイコンはデカくしたいし…
