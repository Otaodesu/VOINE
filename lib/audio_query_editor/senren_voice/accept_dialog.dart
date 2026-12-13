import 'package:material_ui/material_ui.dart';

class RestoreAcceptDialog extends StatelessWidget {
  const RestoreAcceptDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('復元しますか？'),

    actions: [
      TextButton(
        onPressed: () {
          Navigator.of(context).pop(false);
        },
        child: Text('キャンセル'),
      ),
      TextButton(
        onPressed: () {
          Navigator.of(context).pop(true);
        },
        child: Text('OK'),
      ),
    ],
  );
}
