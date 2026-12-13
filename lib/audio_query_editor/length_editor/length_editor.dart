import 'package:material_ui/material_ui.dart';

import '../../audio_query_type/audio_query_type.dart';
import 'length_edit_card.dart';
import 'length_tuning_technique/techniques_dialog.dart';

class LengthEditor extends StatelessWidget {
  const LengthEditor({
    super.key,
    required this.accentPhrases,
    required this.pleaseUpdateLength,
    required this.onLengthChangeEnd,
    required this.pleaseResetThisLength,
  });

  final List<AccentPhrase> accentPhrases;
  final void Function(List<AccentPhrase>) pleaseUpdateLength;
  final void Function(int accentPhraseIndex) onLengthChangeEnd;
  final void Function({required int accentPhraseIndex}) pleaseResetThisLength;

  void _onLengthChanged({required AccentPhrase newAccentPhrase, required int accentPhraseIndex}) {
    final newAccentPhrases = accentPhrases.toList();
    newAccentPhrases[accentPhraseIndex] = newAccentPhrase;

    // 親ウィジェットに変更を通知
    pleaseUpdateLength(newAccentPhrases);
  }

  /// 調声テクニック
  Future<void> _onLengthTuningTechniquesPressed(BuildContext context, {required int accentPhraseIndex}) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return LengthTuningTechniquesDialog(
          accentPhrases: accentPhrases,
          accentPhraseIndex: accentPhraseIndex,
          onResetLengthPressed: () {
            pleaseResetThisLength(accentPhraseIndex: accentPhraseIndex);
          },
          pleaseUpdateAccentPhrases: pleaseUpdateLength,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: accentPhrases.length,
      itemBuilder: (context, index) {
        return Column(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: LengthEditCard(
                accentPhrase: accentPhrases[index],
                onChanged: (newAccentPhrase) =>
                    _onLengthChanged(newAccentPhrase: newAccentPhrase, accentPhraseIndex: index),
                onChangeEnd: () => onLengthChangeEnd(index),
              ),
            ),
            IconButton(
              color: Colors.black45,
              icon: Icon(Icons.mood_rounded),
              onPressed: () => _onLengthTuningTechniquesPressed(context, accentPhraseIndex: index),
            ),
          ],
        );
      },
    );
  }
}
