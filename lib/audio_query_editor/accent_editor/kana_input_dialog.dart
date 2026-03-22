import 'package:flutter/material.dart';

import '../../audio_query_type/audio_query_type.dart';

/// キャンセルした場合はnullを返す
Future<String?> showKanaInputDialog({
  required final AccentPhrase initialAccentPhrase,
  required final BuildContext context,
}) async {
  var initialKatakana = '';
  for (final eachMora in initialAccentPhrase.moras) {
    initialKatakana = initialKatakana + eachMora.text;
  }
  // "ハッシュドポテト"

  final textEditingController = TextEditingController(text: initialKatakana);

  // 全文を選択中にする
  textEditingController.selection = TextSelection(baseOffset: 0, extentOffset: textEditingController.text.length);

  final String? result = await showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('読みを変更する'),
        content: TextField(controller: textEditingController, autofocus: true),
        actions: <Widget>[
          TextButton(
            child: const Text('キャンセル'),
            onPressed: () {
              Navigator.of(context).pop(null);
            },
          ),
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop(textEditingController.text);
            },
          ),
        ],
      );
    },
  );

  // 変更せずOKを押した場合はキャンセルとみなす
  if (result != initialKatakana) {
    return result;
  } else {
    return null;
  }
}
