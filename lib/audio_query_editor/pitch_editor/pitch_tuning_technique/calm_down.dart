import 'dart:math';

import '../../../audio_query_type/audio_query_type.dart';

/// テンションを下げる調声テクニック。
/// 指定したインデックスの AccentPhrase に含まれる全モーラのピッチを2%下げます。
/// - pitch は最小 3.0 まで（下限を下回らない）
/// - 無声化等で pitch が 0 のモーラはそのまま保持します
List<AccentPhrase> calmDown({required List<AccentPhrase> accentPhrases, required int index}) {
  // 範囲外のインデックスの場合はそのまま返す（安全策）
  if (index < 0 || index >= accentPhrases.length) {
    return accentPhrases;
  }

  const rate = 0.98; // 2%減少
  const minPitch = 3.0; // 下限値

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

      // 2%下げて、下限（3.0）を下回らないように制限
      final newPitch = max(mora.pitch * rate, minPitch);

      return mora.copyWith(pitch: newPitch);
    }).toList();

    return phrase.copyWith(moras: updatedMoras);
  }).toList();
}
