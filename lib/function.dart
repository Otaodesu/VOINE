import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle, Clipboard, ClipboardData;
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import 'audio_query_type/audio_query_type.dart';

// 分ける意味ある？🐺
// →こういう系の処理を固める「その他」な場所にする予定.
// →こういう系の処理増えてきた.

// URLを入れたらChromeが起動するよ！っていう関数.
void launchChrome(String targetUrl) async {
  final url = Uri.parse(targetUrl);
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch $url');
  }
}

// テキスト形式でエクスポートするときの内容を作るよ！っていう関数。名前適当すぎやろ.
String makeText(List<types.Message> messages) {
  final thisIsIterable = messages.reversed; // 再生中にリストに変更が加わると例外になるためコピーする.
  final targetMessages = thisIsIterable.toList(); // なおもIterableのため固定する.

  // 本家VOICEVOXの「テキスト読み込み」機能と互換性のあるテキストを作っていく😎.
  final compatibleTexts = <String>[];
  for (var pickedMessage in targetMessages) {
    if (pickedMessage is types.TextMessage) {
      final texts = pickedMessage.text.split('\n'); // 本家さまで読めるように複数行のテキストを分割する.
      for (var pickedText in texts) {
        final compatibleText = '${pickedMessage.author.firstName}(${pickedMessage.author.lastName}),$pickedText';
        print('${DateTime.now()}🤔$compatibleText');
        compatibleTexts.add(compatibleText);
      }
    }
  }

  final compatibleOutput = compatibleTexts.join('\n');
  return compatibleOutput;
}

// インポートしようとしてるJSONテキストともとのメッセージsから新しいメッセージsを作る。エラーならもとのメッセージsを返す.
List<types.Message> combineMessagesFromJson(String? jsonText, List<types.Message> beforeMessages) {
  if (jsonText == null) {
    return beforeMessages;
  }

  var additionalMessages = <types.Message>[];

  try {
    additionalMessages = (jsonDecode(jsonText) as List)
        .map((e) => types.Message.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    print('キャッチ！🤗$eとのことです。なんか見たことあるなこれ。');
    return beforeMessages;
  }

  final updatedMessages = <types.Message>[];

  // 新しいUUIDを振りなおす。なぜ気づかなかったんだ…😵！PADの時すら理解していたというのに…！.
  for (var pickedMessage in additionalMessages) {
    // ↓ここに入ってくるのはテキストメッセージだけじゃない.
    final updatedMessage = (pickedMessage).copyWith(
      id: const Uuid().v4(), // この際だから時刻も振り直します？←くれぐれもupdatedAtはいじるなよ🤬.
    );
    updatedMessages.add(updatedMessage);
  }

  updatedMessages.addAll(beforeMessages);

  return updatedMessages; // こんなんで動くんでしょうか？私はそうは思わにあ😹←←まったくもってそうですね.
}

// 長文を分割する関数。RAM6GBの端末では470文字前後でクラッシュした (モデルのオンデマンド読み込み改造後) 快適な分割方法は要研究.
Future<List<String>> splitTextIfLong(String text) async {
  // 分割したい位置に改行を追加しておく.
  text = text.replaceAll('。', '。\n'); // 句点で改行する。.
  // text = text.replaceAll(RegExp(r'\. '), '.\n'); // ピリオドで改行する。小数点や "Mr. Ohtani" の考慮が必要.

  final splittedTexts = text.split('\n');

  // それでも各インデックスが長文の場合、思い切ってカットしてしまう…があえてコメントアウトした。限界にチャレンジしよう！.
  // for (var i = 0; i <= splittedTexts.length - 1; i++) {
  //   if (splittedTexts[i].length > 1010) {
  //     splittedTexts[i] = splittedTexts[i].substring(0, 1000); // 文字列が存在する必要がある。厳格や.
  //   }
  // }

  for (var i = splittedTexts.length - 1; i >= 0; i--) {
    if (splittedTexts[i] == '' || splittedTexts[i] == ' ') {
      splittedTexts.removeAt(i);
    }
  }

  // if (splittedTexts.length > 1) {
  //   Fluttertoast.showToast(msg: '👺分割します');
  // }

  return splittedTexts;
}

/// 可能なら前回アプリ終了時に自動保存したメッセージを、初回起動時はアセットのメッセージを読み出す。
Future<List<types.Message>> loadDefaultMessagesOrResume() async {
  final folderPath = (await getApplicationDocumentsDirectory()).path; // shared_prefは容量に制限があるらしいのでファイル操作にした
  const fileName = 'messages_for_resume.zrproj'; // ファイル名の変更時は要注意☢️
  final file = File('$folderPath/$fileName');

  if (await file.exists()) {
    print('レジューム用ファイルを発見！${file.path}を読み出します');
    final content = await file.readAsString();
    final restoredMessages = (jsonDecode(content) as List)
        .map((e) => types.Message.fromJson(e as Map<String, dynamic>))
        .toList();
    return restoredMessages;
  } else {
    // 初回起動時はレジューム用ファイルがない
    final response = await rootBundle.loadString('assets/messages.json');
    final defaultMessages = (jsonDecode(response) as List)
        .map((e) => types.Message.fromJson(e as Map<String, dynamic>))
        .toList();
    return defaultMessages;
  }
  // messageのフォーマットに破壊的変更を加えると、文字通り破壊的な結果につながるようになった。インポートもしかり、どんなmessageでも壊れない堅牢な（あるいは無頓着な）実装にしたい。
}

/// 次回起動時にレジュームできるように保存する。たぶんいつ呼び出してもよい。
Future<void> saveMessagesForResume(List<types.Message> messages) async {
  final folderPath = (await getApplicationDocumentsDirectory()).path;
  const fileName = 'messages_for_resume.zrproj'; // ファイル名の変更時は要注意☘
  final file = File('$folderPath/$fileName');

  await file.writeAsString(jsonEncode(messages));
  print('👻メッセージを${file.path}に保存しました！');
}

/// ユーザーアイコンをpickして永続的なフォルダに保存する関数。選択せずに閉じたらnullを返す。
Future<File?> pickUserIcon() async {
  final pickResult = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 500, // アイコンならwidth減らしても十分ちゃう？
  );
  if (pickResult == null) {
    return null;
  }
  print('${DateTime.now()}🤘コピーを開始します！');

  final bytes = await pickResult.readAsBytes();
  final digest = md5.convert(bytes);
  final hash = digest.toString(); // ファイル名そのままでコピーするとダブったときエラいことになりそうなのでハッシュ値にした

  final appDir = await getApplicationDocumentsDirectory();
  final extension = p.extension(pickResult.path); // FileImageは拡張子がなくても表示できるっぽいけど一応

  final savedImage = File('${appDir.path}/$hash$extension');
  await pickResult.saveTo(savedImage.path);

  print('${DateTime.now()}🦊${savedImage.path}に保存しました！');
  return savedImage;
}

/// types.MessageにAudioQueryを格納する関数。
types.Message injectAudioQuery({required types.Message message, required AudioQuery audioQuery}) {
  final asMap = audioQuery.toJson();
  final updatedMetadata = message.metadata ?? {}; // もとのmetadataを保持👻 nullならnull合体演算子でMapを作成😶.
  updatedMetadata['query'] = asMap; // キーの変更時は要注意☢.
  final updatedMessage = message.copyWith(metadata: updatedMetadata);
  return updatedMessage;
}

/// types.MessageからAudioQueryを取り出す関数。
AudioQuery? extractAudioQuery({required types.Message message}) {
  try {
    final query = message.metadata?['query']; // キーの変更時は要注意☘.
    if (query is! Map<String, dynamic>) {
      return null;
    }
    final jsonString = jsonEncode(query); // いったん完全にStringに戻してあげないとうまくいかん…
    final jsonMap = jsonDecode(jsonString);
    return AudioQuery.fromJson(jsonMap);
  } catch (e) {
    print('🤗AudioQueryのパースができませんでした！ $e');
    return null;
  }
}

/// 話者やセリフを変更したときはmetadataに格納したAudioQueryを削除しないと変更前のwavキャッシュが再生されてしまうのでそれ用の関数。そのうちmetadataを他の用途にも悪用…利用するかもしれないので選択的に消す
Map<String, dynamic>? removeAudioQueryFromMetadata(Map<String, dynamic>? metadata) {
  return metadata?.remove('query');
}

/// 指定した1つのメッセージをJSONにしてクリップボードに保存する関数。
Future<void> copyMessageToClipboard({required List<types.Message> messages, required String messageId}) async {
  final index = messages.indexWhere((element) => element.id == messageId);
  if (index == -1) {
    await Fluttertoast.showToast(msg: '👻バグ');
    return;
  }
  final pickedMessages = [messages[index]]; // リストにすることで「プロジェクトを読み込む」と互換性ができる
  final asString = jsonEncode(pickedMessages);

  await Fluttertoast.showToast(msg: 'クリップボードにコピーしました');
  await Clipboard.setData(ClipboardData(text: asString));
}

/// クリップボードにあるList(types.Message)のJSONをデコードして指定したメッセージIDの後ろに追加する関数。
Future<List<types.Message>> pasteMessageFromClipboard({
  required List<types.Message> messages,
  required String messageId,
}) async {
  final clipboardData = await Clipboard.getData('text/plain');
  final clipboardText = clipboardData?.text ?? '';

  var additionalMessages = <types.Message>[];

  try {
    additionalMessages = (jsonDecode(clipboardText) as List)
        .map((e) => types.Message.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    print('キャッチ！🤗$eとのことです。');
    await Fluttertoast.showToast(msg: '😇これは.zrprojではありません…');
    return messages;
  }

  final updatedMessages = <types.Message>[];

  // 新しいUUIDを振りなおす
  for (var pickedMessage in additionalMessages) {
    final updatedMessage = (pickedMessage).copyWith(
      id: const Uuid().v4(), // ←updatedAtはいじるなよ🤬.
    );
    updatedMessages.add(updatedMessage);
  }

  final result = List<types.Message>.from(messages);

  final index = messages.indexWhere((element) => element.id == messageId);
  if (index == -1) {
    await Fluttertoast.showToast(msg: '👻バグ');
    return messages;
  }
  // 最新のメッセージが[0]
  result.insertAll(index, updatedMessages);

  return result;
}
