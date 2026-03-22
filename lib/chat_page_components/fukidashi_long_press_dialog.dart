import 'package:flutter/material.dart';

class FukidashiLongPressDialog extends StatelessWidget {
  const FukidashiLongPressDialog({
    super.key,
    required this.onDeleteMessagePressed,
    required this.onMoveMessageUpPressed,
    required this.onMoveMessageDownPressed,
    required this.onPlayAllBelow,
    required this.onSynthesizeAllBelow,
    required this.onAddMessageBelowPressed,
    required this.onChangeSpeakerPressed,
    required this.onChangeIconPressed,
  });

  final VoidCallback onDeleteMessagePressed;
  final VoidCallback onMoveMessageUpPressed;
  final VoidCallback onMoveMessageDownPressed;
  final VoidCallback onPlayAllBelow;
  final VoidCallback onSynthesizeAllBelow;
  final VoidCallback onAddMessageBelowPressed;
  final VoidCallback onChangeSpeakerPressed;
  final VoidCallback onChangeIconPressed;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: const Text('アクション選択'),
    children: [
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onDeleteMessagePressed();
        },
        child: const ListTile(leading: Icon(Icons.delete_rounded), title: Text('削除する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onMoveMessageUpPressed();
        },
        child: const ListTile(leading: Icon(Icons.move_up_rounded), title: Text('上に移動する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onMoveMessageDownPressed();
        },
        child: const ListTile(leading: Icon(Icons.move_down_rounded), title: Text('下に移動する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onPlayAllBelow();
        },
        child: const ListTile(leading: Icon(Icons.playlist_play_rounded), title: Text('ここから連続再生する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onSynthesizeAllBelow();
        },
        child: const ListTile(leading: Icon(Icons.graphic_eq_rounded), title: Text('この先すべてを音声合成する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onChangeIconPressed();
        },
        child: const ListTile(leading: Icon(Icons.account_circle_rounded), title: Text('アイコンを変更する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onAddMessageBelowPressed();
        },
        child: const ListTile(leading: Icon(Icons.add_comment_rounded), title: Text('セリフを追加する')),
      ),
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onChangeSpeakerPressed();
        },
        child: const ListTile(
          leading: Icon(Icons.social_distance_rounded), // 😳.
          title: Text('話者を変更する\n（入力欄の話者へ）'),
        ),
      ),
    ],
  );
}
