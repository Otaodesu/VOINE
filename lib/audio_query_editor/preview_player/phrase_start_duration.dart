import '../../audio_query_type/audio_query_type.dart';

/// 指定した [accentPhraseIndex] の開始時間を [Duration] で返します。
///
/// - [accentPhraseIndex] が `0` の場合、開始無音（prePhonemeLength）の長さを返します。
/// - [accentPhraseIndex] が `accentPhrases.length` と等しい場合、終了無音（postPhonemeLength）も含めた音声全体の総尺を返します。
/// - 範囲外のインデックスが指定された場合は [RangeError] をスローします。
/// - 算出方法は https://github.com/VOICEVOX/voicevox_core/blob/main/crates/voicevox_core/src/engine/talk/interpret_query.rs より
Duration calculatePhraseStartDuration({required AudioQuery audioQuery, required int accentPhraseIndex}) {
  final phrases = audioQuery.accentPhrases;

  // 0 から phrases.length までの範囲を許容
  RangeError.checkValueInInterval(accentPhraseIndex, 0, phrases.length, 'accentPhraseIndex');

  var totalSeconds = audioQuery.prePhonemeLength;

  // 指定された index の手前までのアクセント句の長さを合算
  for (int i = 0; i < accentPhraseIndex; i++) {
    final phrase = phrases[i];

    // 1. 各モーラの長さを加算
    for (final mora in phrase.moras) {
      if (mora.consonantLength != null) {
        totalSeconds += mora.consonantLength!;
      }
      totalSeconds += mora.vowelLength;
    }

    // 2. 疑問文の語尾上昇 (upspeak)
    // 疑問文かつ最後のモーラのピッチが0でない場合、固定で0.15秒が追加される
    if (phrase.isInterrogative && phrase.moras.isNotEmpty && phrase.moras.last.pitch != 0.0) {
      totalSeconds += 0.15;
    }

    // 3. 句間ポーズ (pause_mora)
    final pauseMora = phrase.pauseMora;
    if (pauseMora != null) {
      if (pauseMora.consonantLength != null) {
        totalSeconds += pauseMora.consonantLength!;
      }
      totalSeconds += pauseMora.vowelLength;
    }
  }

  // 末尾（全体の長さ取得）が指定された場合は、後続無音（postPhonemeLength）も含める
  if (accentPhraseIndex == phrases.length) {
    totalSeconds += audioQuery.postPhonemeLength;
  }

  // speedScale による速度反映 (speedScale が 0 以下などの不正値を防ぐため 0 より大きい場合のみ除算)
  final speedScale = audioQuery.speedScale > 0 ? audioQuery.speedScale : 1.0;
  final actualSeconds = totalSeconds / speedScale;

  // マイクロ秒単位に変換して Duration を生成
  return Duration(microseconds: (actualSeconds * 1000000).round());
}
