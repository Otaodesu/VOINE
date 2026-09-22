import 'package:flutter/material.dart';

import '../../../audio_query_type/audio_query_type.dart';
import 'konnnichiha.dart';

class PitchTuningTechniquesDialog extends StatelessWidget {
  const PitchTuningTechniquesDialog({
    super.key,
    required this.onResetLengthPressed,
    required this.accentPhrases,
    required this.accentPhraseIndex,
    required this.pleaseUpdateAccentPhrases,
  });

  final List<AccentPhrase> accentPhrases;
  final int accentPhraseIndex;
  final Function(List<AccentPhrase>) pleaseUpdateAccentPhrases;
  final VoidCallback onResetLengthPressed;

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: const Text('調声テクニック'),
    children: [
      SimpleDialogOption(
        onPressed: () {
          Navigator.of(context).pop();
          onResetLengthPressed();
        },
        child: const ListTile(
          leading: Icon(Icons.rotate_left_rounded),
          title: Text('ここだけリセット'),
          subtitle: Text('選択中のアクセント句のイントネーションをリセットします'), // 公式エディタのキーボードショートカット名より
        ),
      ),

      if (canUseKonnnichiha(targetAccentPhrases: accentPhrases, targetIndex: accentPhraseIndex))
        SimpleDialogOption(
          onPressed: () {
            Navigator.of(context).pop();
            final updatedAccentPhrases = konnnichiha(
              targetAccentPhrases: accentPhrases,
              targetIndex: accentPhraseIndex,
            );
            pleaseUpdateAccentPhrases(updatedAccentPhrases);
          },
          child: const ListTile(
            leading: Icon(Icons.emoji_people_rounded),
            title: Text('「こんにち→は→」'),
            subtitle: Text('5文字の最後を平坦にします。低い声で効果的。'),
          ),
        ),
    ],
  );
}
