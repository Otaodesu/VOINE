import 'package:material_ui/material_ui.dart';

import '../const/final.dart';
import '../const/voicevox_characters.dart';
import '../function.dart';
import 'downloading_dialog.dart';

class DownloadConfirmationDialog extends StatelessWidget {
  const DownloadConfirmationDialog({super.key, required this.styleId});

  final int styleId;

  /// ダウンロード中ダイアログに進む！
  void _handleStartPressed(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return DownloadingDialog(
          styleId: styleId,
          invokeCascadePop: () {
            Navigator.of(context).pop();
          },
        );
      },
    );
  }

  /// VOICEVOX音声モデルの利用規約を開く
  void _openVvmTerms() {
    launchChrome(
      'https://github.com/VOICEVOX/voicevox_vvm?tab=readme-ov-file#voicevox-%E9%9F%B3%E5%A3%B0%E3%83%A2%E3%83%87%E3%83%AB-%E5%88%A9%E7%94%A8%E8%A6%8F%E7%B4%84',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text('ダウンロードの確認'),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('VOICEVOX音声モデル「${styleIdToVvmNameMap[styleId]}」が必要です'),
          Text('\n以下の話者が追加されます'),
          Divider(),
          Text(_getModelContents(styleIdToVvmNameMap[styleId])),
          Divider(),
          Text('\n最新の利用規約を確認してください'),
          ElevatedButton.icon(
            icon: Icon(Icons.open_in_new_rounded, color: Theme.of(context).colorScheme.secondary),
            label: Text('利用規約を開く', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
            onPressed: _openVvmTerms,
          ),
        ],
      ),

      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('キャンセル')),
        TextButton(onPressed: () => _handleStartPressed(context), child: Text('ダウンロードする')),
      ],
    );
  }
}

/// 任意のモデルファイルに含まれる発話スタイルの一覧を作る関数
String _getModelContents(String? targetVvmName) {
  final result = <String>[];
  for (final eachCharacter in voicevoxCharacters) {
    for (final eachStyle in eachCharacter.styles) {
      if (eachStyle.vvmName == targetVvmName) {
        result.add('${eachCharacter.name}（${eachStyle.name}）'); // 東北きりたん（ノーマル）
      }
    }
  }
  return result.join('\n');
}
