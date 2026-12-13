// ハンバーガーメニュー.
import 'package:material_ui/material_ui.dart';

class HamburgerMenuForChat extends StatelessWidget {
  const HamburgerMenuForChat({
    super.key,
    required this.onExportProjectPressed,
    required this.onExportAsTextPressed,
    required this.onDeleteAllMessagesPressed,
    required this.onImportProjectPressed,
    required this.onEditTextDictionaryPressed,
    required this.onShowSettingsPagePressed,
  });

  final VoidCallback onExportProjectPressed;
  final VoidCallback onDeleteAllMessagesPressed;
  final VoidCallback onExportAsTextPressed;
  final VoidCallback onImportProjectPressed;
  final VoidCallback onEditTextDictionaryPressed;
  final VoidCallback onShowSettingsPagePressed;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: const Text('アクション選択'),
    children: [
      SimpleDialogOption(
        onPressed: onExportAsTextPressed,
        child: const ListTile(leading: Icon(Icons.list_alt_rounded), title: Text('テキストとして書き出す（.txt）')),
      ),
      SimpleDialogOption(
        onPressed: onExportProjectPressed,
        child: const ListTile(leading: Icon(Icons.output_rounded), title: Text('プロジェクトを書き出す（.zrproj）')),
      ),
      SimpleDialogOption(
        onPressed: onImportProjectPressed,
        child: const ListTile(leading: Icon(Icons.exit_to_app_rounded), title: Text('プロジェクトを読み込む（.zrproj）')),
      ),
      SimpleDialogOption(
        onPressed: onEditTextDictionaryPressed,
        child: const ListTile(leading: Icon(Icons.import_contacts_rounded), title: Text('読み方辞書を開く')),
      ),

      SimpleDialogOption(
        onPressed: onShowSettingsPagePressed,
        child: const ListTile(leading: Icon(Icons.settings_rounded), title: Text('設定を開く')),
      ),

      SimpleDialogOption(
        onPressed: onDeleteAllMessagesPressed,
        child: const ListTile(leading: Icon(Icons.delete_forever_rounded), title: Text('すべて削除する')),
      ),
    ],
  );
}
