import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../audio_query_type/audio_query_type.dart';
import 'length_edit_card.dart';

class LengthEditor extends StatelessWidget {
  const LengthEditor({
    super.key,
    required this.accentPhrases,
    required this.onChanged,
    required this.onLengthChangeEnd,
  });

  final List<AccentPhrase> accentPhrases;
  final void Function(List<AccentPhrase>) onChanged;
  final void Function(int accentPhraseIndex) onLengthChangeEnd;

  void _onLengthChanged({
    required int accentPhraseIndex,
    int? moraIndex,
    double? newConsonantLength,
    double? newVowelLength,
    double? newPauseVowelLength,
  }) {
    // ディープコピーを作成して状態を更新
    final newAccentPhrases = accentPhrases.map((phrase) {
      // AccentPhraseの各プロパティをコピー
      return phrase.copyWith(
        moras: phrase.moras.map((mora) => mora.copyWith()).toList(),
        pauseMora: phrase.pauseMora?.copyWith(),
      );
    }).toList();

    final targetPhrase = newAccentPhrases[accentPhraseIndex];

    if (moraIndex != null) {
      final targetMora = targetPhrase.moras[moraIndex];

      // 新しいMoraオブジェクトを作成して長さを更新
      final updatedMora = targetMora.copyWith(
        consonantLength: newConsonantLength ?? targetMora.consonantLength,
        vowelLength: newVowelLength ?? targetMora.vowelLength,
      );

      // 更新したMoraでリストを置き換え
      final List<Mora> updatedMoras = List.from(targetPhrase.moras);
      updatedMoras[moraIndex] = updatedMora;

      final updatedAccentPhrase = targetPhrase.copyWith(moras: updatedMoras);
      newAccentPhrases[accentPhraseIndex] = updatedAccentPhrase;
    } else if (newPauseVowelLength != null && targetPhrase.pauseMora != null) {
      final updatedPauseMora = targetPhrase.pauseMora!.copyWith(vowelLength: newPauseVowelLength);
      final updatedAccentPhrase = targetPhrase.copyWith(pauseMora: updatedPauseMora);
      newAccentPhrases[accentPhraseIndex] = updatedAccentPhrase;
    }

    // 親ウィジェットに変更を通知
    onChanged(newAccentPhrases);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: .end,
          children: [
            IconButton(
              color: Colors.black45,
              icon: Icon(Icons.undo_rounded),
              onPressed: () {
                Fluttertoast.showToast(msg: 'この機能はありません');
              },
            ),
            IconButton(
              color: Colors.black45,
              icon: Icon(Icons.redo_rounded),
              onPressed: () {
                Fluttertoast.showToast(msg: 'この機能はありません');
              },
            ),
            SizedBox(width: 8),
          ],
        ),

        Expanded(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: accentPhrases.length,
            itemBuilder: (context, index) {
              return LengthEditCard(
                accentPhrase: accentPhrases[index],
                onChanged:
                    ({
                      int? moraIndex,
                      double? newConsonantLength,
                      double? newVowelLength,
                      double? newPauseVowelLength,
                    }) {
                      _onLengthChanged(
                        accentPhraseIndex: index,
                        moraIndex: moraIndex,
                        newConsonantLength: newConsonantLength,
                        newVowelLength: newVowelLength,
                        newPauseVowelLength: newPauseVowelLength,
                      );
                    },
                onChangeEnd: () {
                  onLengthChangeEnd(index);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
