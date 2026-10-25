import 'dart:math';

import '../../../audio_query_type/audio_query_type.dart';

/// テンションを上げる調声テクニック。
/// 指定したインデックスの AccentPhrase に含まれる全モーラのピッチを2%上げます。
/// - pitch は最大 6.5 まで（上限を超えない）
/// - 無声化等で pitch が 0 のモーラはそのまま保持します
List<AccentPhrase> cheerUp({required List<AccentPhrase> accentPhrases, required int index}) {
  // 範囲外のインデックスの場合はそのまま返す（安全策）
  if (index < 0 || index >= accentPhrases.length) {
    return accentPhrases;
  }

  const rate = 1.02; // 2%増加
  const maxPitch = 6.5; // 上限値

  return accentPhrases.asMap().entries.map((entry) {
    final i = entry.key;
    final phrase = entry.value;

    // 指定されたインデックス以外のアクセント句はそのまま
    if (i != index) {
      return phrase;
    }

    // 指定されたインデックスのアクセント句内のモーラを更新
    final updatedMoras = phrase.moras.map((mora) {
      // 元のピッチが 0（無声モーラなど）の場合は変更しない
      if (mora.pitch <= 0.0) {
        return mora;
      }

      // 2%上げて、最大 6.5 に制限
      final newPitch = min(mora.pitch * rate, maxPitch);

      return mora.copyWith(pitch: newPitch);
    }).toList();

    return phrase.copyWith(moras: updatedMoras);
  }).toList();
}
