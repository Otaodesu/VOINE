import 'package:flutter/material.dart';

import '../../audio_query_type/audio_query_type.dart';
import 'accent_rule_graph.dart';
import 'kana_popup_menu.dart';

/// AccentPhraseごとにスライダーでアクセント位置を変更できるUI
Widget accentEditCard({
  required final AccentPhrase accentPhrase,
  required final ValueChanged<int> onAccentChanged,
  required final Function() onAccentChangeEnd,
  required final ValueChanged<int> onSplitRightMoraPressed,
  required final Function() onCombineLeftAccentPhrasePressed,
  required final Function() onCombineRightAccentPhrasePressed,
  required final Function() onEditKatakanaPressed,
}) {
  return Card(
    child: Row(
      children: [
        SizedBox(
          width: accentPhrase.moras.length * 48 + 48, // IconButtonのデフォルトが48でプラス余白…的な…
          child: Column(
            children: [
              // セリフのカタカナ表記（ハ ッ シュ ド ポ テ ト）
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(accentPhrase.moras.length, (index) {
                  return SizedBox(
                    height: 48,
                    width: 48,
                    child: kanaPopupMenu(
                      katakana: accentPhrase.moras[index].text,
                      moraIndex: index,
                      moraLength: accentPhrase.moras.length,
                      onSplitLeftMoraPressed: () => onSplitRightMoraPressed(index - 1), // 1つ左のモーラ右側を分割するってことにする
                      onSplitRightMoraPressed: () => onSplitRightMoraPressed(index),
                      onCombineLeftAccentPhrasePressed: onCombineLeftAccentPhrasePressed,
                      onCombineRightAccentPhrasePressed: onCombineRightAccentPhrasePressed,
                      onEditKatakanaPressed: onEditKatakanaPressed,
                    ),
                  );
                }),
              ),

              // アクセント法則の折れ線グラフ
              Container(
                margin: EdgeInsets.only(left: 24, right: 24),
                height: 80,
                child: AccentRuleGraph(accentPhrase: accentPhrase),
              ),

              SizedBox(height: 8),

              // アクセント位置を変更するスライダー
              Slider(
                value: accentPhrase.accent.toDouble(),
                onChanged: (double value) {
                  onAccentChanged(value.toInt());
                },
                onChangeEnd: (_) => onAccentChangeEnd(), // 指を離すと発動する
                min: 1, // 何度でも言う: accentの最小値は1だよ！
                max: accentPhrase.moras.length.toDouble(),
                divisions: accentPhrase.moras.length - 1 == 0
                    ? null // divisionsに0を入れるとぶっ壊れるため。ウィジェットを非表示にするなら高さを合わせないといけないし…
                    : accentPhrase.moras.length - 1,
              ),
            ],
          ),
        ),

        // 句読点を表示したりしなかったりする
        if (accentPhrase.pauseMora != null)
          Align(
            alignment: AlignmentGeometry.topCenter,
            child: SizedBox(
              height: 48,
              width: 24,
              child: Align(child: Text('、', textAlign: TextAlign.center)),
            ),
          ),

        // ？を表示したりしなかったりする
        if (accentPhrase.isInterrogative)
          Align(
            alignment: AlignmentGeometry.topCenter,
            child: SizedBox(
              height: 48,
              width: 24,
              child: Align(child: Text('？', textAlign: TextAlign.center)),
            ),
          ),
      ],
    ),
  );
}
