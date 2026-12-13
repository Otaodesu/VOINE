import 'package:material_ui/material_ui.dart';

class DownloadErrorDialog extends StatelessWidget {
  const DownloadErrorDialog({super.key, required this.invokeCascadePop, required this.errorMessage});

  final VoidCallback invokeCascadePop;
  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        surfaceTintColor: Theme.of(context).colorScheme.error,
        icon: Text('😇'),
        content: Text('ダウンロードできませんでした…\n\nエラーメッセージ: $errorMessage'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              invokeCascadePop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
