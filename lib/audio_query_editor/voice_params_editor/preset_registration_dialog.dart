import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

class PresetRegistrationDialog extends StatelessWidget {
  const PresetRegistrationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const Text('プリセットの保存先'),
      children: [
        SimpleDialogOption(
          onPressed: () => Fluttertoast.showToast(msg: '🥰この機能はありません'),
          child: const ListTile(
            leading: Icon(Icons.language_rounded),
            title: Text('グローバルデフォルトプリセット'),
            subtitle: Text('全員のセリフに自動的に適用されます。'),
          ),
        ),

        SimpleDialogOption(
          onPressed: () => Fluttertoast.showToast(msg: '🥰この機能はありません'),
          child: const ListTile(
            leading: Icon(Icons.face_rounded),
            title: Text('ローカルデフォルトプリセット'),
            subtitle: Text('この話者の、この発話スタイルのセリフに自動的に適用されます。\nグローバルデフォルトプリセットより優先されます。'),
          ),
        ),

        SimpleDialogOption(
          onPressed: () => Fluttertoast.showToast(msg: '🥰この機能はありません'),
          child: const ListTile(
            leading: Icon(Icons.family_restroom_rounded),
            title: Text('グローバルプリセット'),
            subtitle: Text('全員が利用できるフォルダに追加します。'),
          ),
        ),

        SimpleDialogOption(
          onPressed: () => Fluttertoast.showToast(msg: '🥰この機能はありません'),
          child: const ListTile(
            leading: Icon(Icons.folder_shared_outlined),
            title: Text('ローカルプリセット'),
            subtitle: Text('この話者の専用フォルダに追加します。'),
          ),
        ),
      ],
    );
  }
}
