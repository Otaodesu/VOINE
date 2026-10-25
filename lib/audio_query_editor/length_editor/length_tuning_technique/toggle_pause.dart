import '../../../audio_query_type/audio_query_type.dart';

/// 句読点を追加できるかどうかを判定する
/// 通常、文末のアクセント句には句読点がつかない（postPhonemeLengthで制御される）ため、最後のアクセント句は除外する
bool canAddPause({required List<AccentPhrase> targetAccentPhrases, required int targetIndex}) {
  if (targetIndex < 0 || targetIndex >= targetAccentPhrases.length - 1) {
    return false;
  }
  return targetAccentPhrases[targetIndex].pauseMora == null;
}

/// 句読点を外せるかどうかを判定する
bool canRemovePause({required List<AccentPhrase> targetAccentPhrases, required int targetIndex}) {
  if (targetIndex < 0 || targetIndex >= targetAccentPhrases.length) {
    return false;
  }
  return targetAccentPhrases[targetIndex].pauseMora != null;
}

/// 調声テクニック: アクセント句に句読点（ポーズ）を追加する
List<AccentPhrase> addPause({required List<AccentPhrase> targetAccentPhrases, required int targetIndex}) {
  if (!canAddPause(targetAccentPhrases: targetAccentPhrases, targetIndex: targetIndex)) {
    return targetAccentPhrases;
  }

  final oldPhrase = targetAccentPhrases[targetIndex];
  final pauseMora = Mora(
    text: '、',
    consonant: null,
    consonantLength: null,
    vowel: 'pau',
    vowelLength: 0.3, // まぁ0.3でいいんちゃう？
    pitch: 0.0,
  );

  final updatedPhrase = oldPhrase.copyWith(pauseMora: pauseMora);
  final newAccentPhrases = List<AccentPhrase>.from(targetAccentPhrases);
  newAccentPhrases[targetIndex] = updatedPhrase;

  return newAccentPhrases;
}

/// 調声テクニック: アクセント句から句読点（ポーズ）を削除する
List<AccentPhrase> removePause({required List<AccentPhrase> targetAccentPhrases, required int targetIndex}) {
  if (!canRemovePause(targetAccentPhrases: targetAccentPhrases, targetIndex: targetIndex)) {
    return targetAccentPhrases;
  }

  final oldPhrase = targetAccentPhrases[targetIndex];
  final updatedPhrase = oldPhrase.copyWith(pauseMora: null);
  final newAccentPhrases = List<AccentPhrase>.from(targetAccentPhrases);
  newAccentPhrases[targetIndex] = updatedPhrase;

  return newAccentPhrases;
}
