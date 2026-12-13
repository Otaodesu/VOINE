import 'package:material_ui/material_ui.dart';

import '../../../audio_query_type/audio_query_type.dart';
import 'toggle_pause.dart';

class LengthTuningTechniquesDialog extends StatelessWidget {
  const LengthTuningTechniquesDialog({
    super.key,
    required this.accentPhrases,
    required this.accentPhraseIndex,
    required this.onResetLengthPressed,
    required this.pleaseUpdateAccentPhrases,
  });

  final List<AccentPhrase> accentPhrases;
  final int accentPhraseIndex;
  final VoidCallback onResetLengthPressed;
  final ValueChanged<List<AccentPhrase>> pleaseUpdateAccentPhrases;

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
          leading: Icon(Icons.restart_alt_rounded),
          title: Text('ここだけリセット'),
          subtitle: Text('このアクセント句の長さをリセットします'),
        ),
      ),

      if (canAddPause(targetAccentPhrases: accentPhrases, targetIndex: accentPhraseIndex))
        SimpleDialogOption(
          onPressed: () {
            Navigator.of(context).pop();
            final updatedAccentPhrases = addPause(targetAccentPhrases: accentPhrases, targetIndex: accentPhraseIndex);
            pleaseUpdateAccentPhrases(updatedAccentPhrases);
          },
          child: const ListTile(
            leading: Icon(Icons.hourglass_top_rounded),
            title: Text('句読点をつける'),
            subtitle: Text('このアクセント句の後にポーズ（読点）を挿入します'),
          ),
        ),

      if (canRemovePause(targetAccentPhrases: accentPhrases, targetIndex: accentPhraseIndex))
        SimpleDialogOption(
          onPressed: () {
            Navigator.of(context).pop();
            final updatedAccentPhrases = removePause(
              targetAccentPhrases: accentPhrases,
              targetIndex: accentPhraseIndex,
            );
            pleaseUpdateAccentPhrases(updatedAccentPhrases);
          },
          child: const ListTile(
            leading: Icon(Icons.hourglass_disabled_rounded),
            title: Text('句読点を外す'),
            subtitle: Text('このアクセント句の後のポーズ（読点）を削除します'),
          ),
        ),
    ],
  );
}
