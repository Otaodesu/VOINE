import '../../audio_query_type/audio_query_type.dart';

/// 右のAccentPhraseを連結する
List<AccentPhrase> combineRightAccentPhrase({
  required final List<AccentPhrase> accentPhrases,
  required final int targetAccentPhraseIndex,
}) {
  if (targetAccentPhraseIndex < 0 || targetAccentPhraseIndex == accentPhrases.length) {
    print('それはできないよ！');
    return accentPhrases;
  }

  final leftAccentPhrase = accentPhrases[targetAccentPhraseIndex];
  final rightAccentPhrase = accentPhrases[targetAccentPhraseIndex + 1];

  print(leftAccentPhrase.moras + rightAccentPhrase.moras);

  final newAccentPhrase = AccentPhrase(
    moras: leftAccentPhrase.moras + rightAccentPhrase.moras,
    accent: leftAccentPhrase.accent,
    pauseMora: rightAccentPhrase.pauseMora,
    isInterrogative: rightAccentPhrase.isInterrogative,
  );

  // 最終的な組み立て作業をする
  final updatedAccentPhrases = <AccentPhrase>[];
  for (var i = 0; i < accentPhrases.length; i++) {
    if (i == targetAccentPhraseIndex) {
      updatedAccentPhrases.add(newAccentPhrase);
    } else if (i == targetAccentPhraseIndex + 1) {
      continue;
    } else {
      updatedAccentPhrases.add(accentPhrases[i]);
    }
  }
  return updatedAccentPhrases;
}
