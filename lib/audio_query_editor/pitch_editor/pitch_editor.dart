import 'package:material_ui/material_ui.dart';

import '../../audio_query_type/audio_query_type.dart';
import 'pitch_edit_card.dart';
import 'pitch_tuning_technique/techniques_dialog.dart';
import 'toggle_voiced_unvoiced.dart';

class PitchEditor extends StatelessWidget {
  const PitchEditor({
    super.key,
    required this.accentPhrases,
    required this.pleaseUpdatePitch,
    required this.onPitchChangeEnd,
    required this.pleaseResetThisPitch,
  });

  final List<AccentPhrase> accentPhrases;
  final Function(List<AccentPhrase>) pleaseUpdatePitch;
  final void Function(int accentPhraseIndex) onPitchChangeEnd;
  final void Function({required int accentPhraseIndex}) pleaseResetThisPitch;

  void _handlePitchChanged({required int accentPhraseIndex, required int moraIndex, required double pitch}) {
    final updatedMora = accentPhrases[accentPhraseIndex].moras[moraIndex].copyWith(pitch: pitch);

    final updatedMoras = accentPhrases[accentPhraseIndex].moras.toList();
    updatedMoras[moraIndex] = updatedMora;
    final updatedAccentPhrase = accentPhrases[accentPhraseIndex].copyWith(moras: updatedMoras);

    final updatedAccentPhrases = accentPhrases.toList();
    updatedAccentPhrases[accentPhraseIndex] = updatedAccentPhrase;

    pleaseUpdatePitch(updatedAccentPhrases);
  }

  /// 有声と無声を切り替える
  void _toggleVoicedUnvoiced({required int accentPhraseIndex, required int moraIndex}) {
    final newAccentPhrase = toggleVoicedUnvoiced(
      targetAccentPhrase: accentPhrases[accentPhraseIndex],
      moraIndex: moraIndex,
    );

    final newAccentPhrases = accentPhrases.toList();
    newAccentPhrases[accentPhraseIndex] = newAccentPhrase;

    pleaseUpdatePitch(newAccentPhrases);
    onPitchChangeEnd(accentPhraseIndex);
  }

  /// 調声テクニック
  Future<void> _onPitchTuningTechniquesPressed(BuildContext context, {required int accentPhraseIndex}) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return PitchTuningTechniquesDialog(
          accentPhrases: accentPhrases,
          accentPhraseIndex: accentPhraseIndex,
          onResetLengthPressed: () => pleaseResetThisPitch(accentPhraseIndex: accentPhraseIndex),
          pleaseUpdateAccentPhrases: (newAccentPhrases) {
            pleaseUpdatePitch(newAccentPhrases);
            onPitchChangeEnd(accentPhraseIndex);
          },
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
              child: pitchEditCard(
                accentPhrase: accentPhrases[index],
                onPitchChanged: ({required int moraIndex, required double newPitch}) =>
                    _handlePitchChanged(accentPhraseIndex: index, moraIndex: moraIndex, pitch: newPitch),
                onPitchChangeEnd: () => onPitchChangeEnd(index),
                onKanaLabelPressed: ({required int moraIndex}) =>
                    _toggleVoicedUnvoiced(accentPhraseIndex: index, moraIndex: moraIndex),
              ),
            ),
            IconButton(
              color: Colors.black45,
              icon: Icon(Icons.mood_rounded),
              onPressed: () => _onPitchTuningTechniquesPressed(context, accentPhraseIndex: index),
            ),
          ],
        );
      },
    );
  }
}
