import 'package:flutter/material.dart';

/// TextButton風にカスタマイズしたPopupMenuButton
Widget kanaPopupMenu({
  required final String katakana, // 1つのモーラに含まれるカタカナは1文字「ア」または2文字「シュ」
  required final int moraIndex, // AccentPhrase内のこのモーラのIndex
  required final int moraLength, // AccentPhrase内に含まれるモーラの数
  required Function() onSplitLeftMoraPressed,
  required Function() onSplitRightMoraPressed,
  required Function() onCombineLeftAccentPhrasePressed,
  required Function() onCombineRightAccentPhrasePressed,
  required Function() onEditKatakanaPressed,
}) {
  return PopupMenuButton<_KanaMenuEnum>(
    child: Center(child: Text(katakana, textAlign: TextAlign.center)),

    onSelected: (_KanaMenuEnum selected) {
      // アイテムが選択された時の処理
      switch (selected) {
        case _KanaMenuEnum.splitLeftMora:
          onSplitLeftMoraPressed();
        case _KanaMenuEnum.splitRightMora:
          onSplitRightMoraPressed();
        case _KanaMenuEnum.combineLeftAccentPhrase:
          onCombineLeftAccentPhrasePressed();
        case _KanaMenuEnum.combineRightAccentPhrase:
          onCombineRightAccentPhrasePressed();
        case _KanaMenuEnum.editKatakana:
          onEditKatakanaPressed();
      }
    },

    itemBuilder: (BuildContext context) {
      return <PopupMenuEntry<_KanaMenuEnum>>[
        //AccentPhrase内のどの位置にあるかに応じて表示する項目を制御する
        if (moraIndex != 0 && moraLength != 1)
          PopupMenuItem<_KanaMenuEnum>(
            value: _KanaMenuEnum.splitLeftMora,
            child: ListTile(
              leading: Transform.flip(flipX: true, child: Icon(Icons.cut_rounded)),
              title: Text('左の音を切り離す'),
            ),
          ),

        if (moraIndex != moraLength - 1 && moraLength != 1)
          PopupMenuItem<_KanaMenuEnum>(
            value: _KanaMenuEnum.splitRightMora,
            child: ListTile(leading: Icon(Icons.cut_rounded), title: Text('右の音を切り離す')),
          ),

        if (moraIndex == 0)
          PopupMenuItem<_KanaMenuEnum>(
            value: _KanaMenuEnum.combineLeftAccentPhrase,
            child: ListTile(leading: Icon(Icons.join_left_rounded), title: Text('左のフレーズと連結する')),
          ),

        if (moraIndex == moraLength - 1)
          PopupMenuItem<_KanaMenuEnum>(
            value: _KanaMenuEnum.combineRightAccentPhrase,
            child: ListTile(leading: Icon(Icons.join_right_rounded), title: Text('右のフレーズと連結する')),
          ),

        PopupMenuItem<_KanaMenuEnum>(
          value: _KanaMenuEnum.editKatakana,
          child: ListTile(leading: Icon(Icons.edit_rounded), title: Text('読みを変更する')),
        ),
      ];
    },
  );
}

enum _KanaMenuEnum { splitLeftMora, splitRightMora, combineLeftAccentPhrase, combineRightAccentPhrase, editKatakana }

// タップした位置の上にメニューを表示してカタカナが隠れないようにしたいけど座標を直接扱わないといけなさそう
