import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import '../const/voicevox_characters.dart';

Future<void> showVoiceStyleLongPressDialog({
  required VoicevoxCharacter character,
  required VoiceStyle style,
  required BuildContext context,
  required VoidCallback onSetUserIconPressed,
}) async {
  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('${character.name}（${style.name}）'), // あんこもん（よわよわ）
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.account_circle_rounded),
            title: const Text('アイコンを設定する'),
            onTap: () {
              Navigator.pop(context);
              onSetUserIconPressed();
            },
          ),
          ListTile(
            leading: const Icon(Icons.gite_rounded),
            title: const Text('『ボイボ寮』に行く'),
            onTap: () {
              Fluttertoast.showToast(msg: 'この機能はありません');
            },
          ),
          ListTile(
            leading: const Icon(Icons.format_list_bulleted_rounded),
            title: const Text('並べ替える'),
            onTap: () {
              Fluttertoast.showToast(msg: 'この機能もありません');
            },
          ),
        ],
      ),
    ),
  );
}
