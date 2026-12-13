import 'package:material_ui/material_ui.dart';

class DownloadSuccessDialog extends StatelessWidget {
  const DownloadSuccessDialog({super.key, required this.invokeCascadePop});

  /// ダイアログを重ねて表示するようにしたので、それらをまとめて閉じるためにPopを連鎖させる
  final VoidCallback invokeCascadePop;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        icon: Text('😸'),
        content: Text('ダウンロードが完了しました'),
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
