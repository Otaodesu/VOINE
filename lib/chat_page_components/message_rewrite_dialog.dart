import 'package:flutter/material.dart';

/// キャンセルしたらそのまま返す
Future<String> showMessageRewriteDialog({
  required final String initialText,
  required final BuildContext context,
}) async {
  final textEditingController = TextEditingController(text: initialText);

  final String? result = await showDialog<String>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('セリフの編集'),
        content: TextField(controller: textEditingController, maxLines: null),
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

  if (result == null) {
    return initialText;
  }

  return result;
}
