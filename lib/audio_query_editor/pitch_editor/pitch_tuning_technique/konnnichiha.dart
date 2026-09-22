import 'package:fluttertoast/fluttertoast.dart';

import '../../../audio_query_type/audio_query_type.dart';

/// 調声テクニック: 「こんにちは」の末尾が下がってしまい違和感があるときに使う。低い声のときに効果的。
List<AccentPhrase> konnnichiha({required List<AccentPhrase> targetAccentPhrases, required int targetIndex}) {
  if (!canUseKonnnichiha(targetAccentPhrases: targetAccentPhrases, targetIndex: targetIndex)) {
    return targetAccentPhrases;
  }

  final oldKonnnichiha = targetAccentPhrases[targetIndex];

  final newChiPitch =
      (oldKonnnichiha.moras[2].pitch - oldKonnnichiha.moras[3].pitch) / 2 + oldKonnnichiha.moras[3].pitch;

  final newWaPitch = (newChiPitch - oldKonnnichiha.moras[4].pitch) / 1.4 + oldKonnnichiha.moras[4].pitch;

  // 範囲チェック
  if (newChiPitch < 3.00 || newChiPitch > 6.50 || newWaPitch < 3.00 || newWaPitch > 6.50) {
    Fluttertoast.showToast(msg: 'この値は対応していません');
    return targetAccentPhrases;
  }

  final newChiMora = oldKonnnichiha.moras[3].copyWith(pitch: newChiPitch);
  final newWaMora = oldKonnnichiha.moras[4].copyWith(pitch: newWaPitch);

  final newMoras = List<Mora>.from(oldKonnnichiha.moras);
  newMoras[3] = newChiMora;
  newMoras[4] = newWaMora;

  final newKonnnichiha = oldKonnnichiha.copyWith(moras: newMoras);

  final newAccentPhrases = List<AccentPhrase>.from(targetAccentPhrases);
  newAccentPhrases[targetIndex] = newKonnnichiha;
  print(
    '「ち」のpitchが${targetAccentPhrases[targetIndex].moras[3].pitch}から${newAccentPhrases[targetIndex].moras[3].pitch}に',
  );
  print(
    '「は」のpitchが${targetAccentPhrases[targetIndex].moras[4].pitch}から${newAccentPhrases[targetIndex].moras[4].pitch}になりました',
  );

  return newAccentPhrases;
}

bool canUseKonnnichiha({required List<AccentPhrase> targetAccentPhrases, required int targetIndex}) {
  if (targetAccentPhrases[targetIndex].moras.length == 5) {
    return true;
  } else {
    return false;
  }
}
