import 'package:material_ui/material_ui.dart';

import '../../audio_query_type/audio_query_type.dart';
import 'accent_edit_card.dart';
import 'combine_right_accent_phrase.dart';
import 'kana_input_dialog.dart';
import 'split_right_mora.dart';

// 🎃AccentPhrase.accentはList[index]とは違って1から数え始める！！！いや日本語的にはそうなんかもしれんけど！

/// アクセント位置を編集するUI。本家の「アクセント」タブをパk…再現する
class AccentEditor extends StatelessWidget {
  /// 表示するAccentPhrases
  final List<AccentPhrase> accentPhrases;

  /// 編集後のAccentPhrasesを返す。pitchやlengthの再生成をまだしていない生の状態。
  final ValueChanged<List<AccentPhrase>> pleaseUpdateThenInferPitchAndLength;

  /// プレビュー再生までお願いします、っていうコールバック
  final void Function({required int previewAccentPhraseIndex}) pleaseInferPitchAndLengthThenPreview;

  /// 読みがなを変更したいAccentPhraseがありますよ、っていうコールバック
  final void Function({required int accentPhraseIndex, required String updatedText}) pleaseApplyKatakanaEdit;

  const AccentEditor({
    super.key,
    required this.accentPhrases,
    required this.pleaseUpdateThenInferPitchAndLength,
    required this.pleaseApplyKatakanaEdit,
    required this.pleaseInferPitchAndLengthThenPreview,
  });

  void _splitRightMora({required int accentPhraseIndex, required int moraIndex}) {
    final updatedAccentPhrases = splitRightMora(
      accentPhrases: accentPhrases,
      targetAccentPhraseIndex: accentPhraseIndex,
      targetMoraIndex: moraIndex,
    );
    pleaseUpdateThenInferPitchAndLength(updatedAccentPhrases);
  }

  void _combineRightAccentPhrase({required int accentPhraseIndex}) {
    final updatedAccentPhrases = combineRightAccentPhrase(
      accentPhrases: accentPhrases,
      targetAccentPhraseIndex: accentPhraseIndex,
    );
    pleaseUpdateThenInferPitchAndLength(updatedAccentPhrases);
  }

  void _updateAccentPosition({required int accentPhraseIndex, required int accentPosition}) {
    final updatedAccentPhrase = accentPhrases[accentPhraseIndex].copyWith(accent: accentPosition);
    final updatedAccentPhrases = List<AccentPhrase>.from(accentPhrases);
    updatedAccentPhrases[accentPhraseIndex] = updatedAccentPhrase;
    pleaseUpdateThenInferPitchAndLength(updatedAccentPhrases);
  }

  void _handleAccentChangeEnd({required int accentPhraseIndex}) {
    pleaseInferPitchAndLengthThenPreview(previewAccentPhraseIndex: accentPhraseIndex);
  }

  Future<void> _handleEditKatakanaPressed({required int accentPhraseIndex, required BuildContext context}) async {
    final result = await showKanaInputDialog(context: context, initialAccentPhrase: accentPhrases[accentPhraseIndex]);

    if (result == null) {
      return;
    }
    pleaseApplyKatakanaEdit(accentPhraseIndex: accentPhraseIndex, updatedText: result);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        SizedBox(
          height: 200, // このタイミングで高さを確定してListViewに教えてあげないとエラーになる
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 8),
            itemCount: accentPhrases.length,
            itemBuilder: (context, index) {
              return accentEditCard(
                accentPhrase: accentPhrases[index],
                onAccentChanged: (int value) {
                  _updateAccentPosition(accentPhraseIndex: index, accentPosition: value);
                },
                onAccentChangeEnd: () {
                  _handleAccentChangeEnd(accentPhraseIndex: index);
                },
                onSplitRightMoraPressed: (int moraIndex) {
                  _splitRightMora(accentPhraseIndex: index, moraIndex: moraIndex);
                },
                onCombineLeftAccentPhrasePressed: () {
                  _combineRightAccentPhrase(accentPhraseIndex: index - 1); // 1つ左のAccentPhraseの右に結合するってことにする
                },
                onCombineRightAccentPhrasePressed: () {
                  _combineRightAccentPhrase(accentPhraseIndex: index);
                },
                onEditKatakanaPressed: () {
                  _handleEditKatakanaPressed(accentPhraseIndex: index, context: context);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 48),
      ],
    );
  }
}
