import 'package:fluttertoast/fluttertoast.dart';

import '../../audio_query_type/audio_query_type.dart';

/// 有声化と無声化を切り替える
AccentPhrase toggleVoicedUnvoiced({required final AccentPhrase targetAccentPhrase, required final int moraIndex}) {
  final targetMora = targetAccentPhrase.moras[moraIndex];

  if (!['U', 'I', 'i', 'u'].contains(targetMora.vowel)) {
    Fluttertoast.showToast(msg: 'イ段とウ段以外の音は無声化できません');
    return targetAccentPhrase;
  }

  final Mora updatedMora;

  if (targetMora.pitch == 0) {
    // 無声なら有声化する
    updatedMora = targetMora.copyWith(
      vowel: targetMora.vowel.toUpperCase(),
      pitch: 5.5, // 本家エディターでは、有声化すると必ずこの値がセットされる
    );
  } else {
    // 有声なら無声化する
    updatedMora = targetMora.copyWith(vowel: targetMora.vowel.toLowerCase(), pitch: 0.0);
  }

  final updatedMoras = targetAccentPhrase.moras.toList();
  updatedMoras[moraIndex] = updatedMora;

  final updatedAccentPhrase = targetAccentPhrase.copyWith(moras: updatedMoras);
  return updatedAccentPhrase;
}

// 本家VOICEVOXエディターのソースコードをGeminiに解析してもらって作った。ライセンス表記がいるとのことなので以下に示す。
// This code is ported from VOICEVOX (LGPL v3)
// https://github.com/VOICEVOX/voicevox
// Developed by Hiroshiba Kazuyuki (@hiho_karuta) and the VOICEVOX community
