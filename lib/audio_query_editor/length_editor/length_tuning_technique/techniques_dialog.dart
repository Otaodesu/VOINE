import 'package:flutter/material.dart';

class LengthTuningTechniquesDialog extends StatelessWidget {
  const LengthTuningTechniquesDialog({super.key, required this.onResetLengthPressed});

  final VoidCallback onResetLengthPressed;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: const Text('調声テクニック'),
    children: [
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onResetLengthPressed();
        },
        child: const ListTile(
          leading: Icon(Icons.restart_alt_rounded),
          title: Text('ここだけリセット'),
          subtitle: Text('選択中のアクセント句の長さをリセットします'),
        ),
      ),
    ],
  );
}
