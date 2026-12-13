import 'package:material_ui/material_ui.dart';

import 'download_vvm.dart';
import 'error_dialog.dart';
import 'success_dialog.dart';

/// ダウンロード中に表示するダイアログ。ダウンロードを実際に行う関数と密結合しているので、密に連携を取れるということです。
class DownloadingDialog extends StatefulWidget {
  const DownloadingDialog({super.key, required this.invokeCascadePop, required this.styleId});

  final int styleId;
  final VoidCallback invokeCascadePop;

  @override
  State<StatefulWidget> createState() => _DownloadingDialogState();
}

class _DownloadingDialogState extends State<DownloadingDialog> {
  /// CircularProgressIndicatorのかわりに出してみたんです。
  String _progressText = '🐸';

  /// 他のダイアログに遷移したあとでsetStateすると壊れるため
  bool _isDownloading = false;

  Future<void> _letsStartDownload() async {
    _isDownloading = true;
    final result = await downloadVVM(styleId: widget.styleId); // ↕️時間経過あり
    _isDownloading = false;

    if (result is Success) {
      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return DownloadSuccessDialog(
            invokeCascadePop: () {
              Navigator.of(context).pop();
              widget.invokeCascadePop();
            },
          );
        },
      );
    }

    if (result is Error) {
      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return DownloadErrorDialog(
            invokeCascadePop: () {
              Navigator.of(context).pop();
              widget.invokeCascadePop();
            },
            errorMessage: result.errorMessage, // Error型であることが確定したときだけ.errorMessageにアクセスできる！
          );
        },
      );
    }
  }

  Future<void> _progressTextIncrementDaemon() async {
    await Future.delayed(const Duration(seconds: 2));
    while (_isDownloading) {
      setState(() {
        _progressText = '$_progressText🐸';
      });
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  @override
  void initState() {
    super.initState();
    _letsStartDownload();
    _progressTextIncrementDaemon();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false, child: AlertDialog(title: Text('ダウンロードしています…'), content: Text(_progressText)));
  }
}
