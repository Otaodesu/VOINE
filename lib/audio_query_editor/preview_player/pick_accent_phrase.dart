import '../../audio_query_type/audio_query_type.dart';

/// プレビュー再生のためにAccentPhrase1つだけのAudioQueryを作る
AudioQuery pickSelectedAccentPhrase({
  required final AudioQuery audioQuery,
  required final int targetAccentPhraseIndex,
}) {
  /// AccentPhrasesはミュータブル！ copyWithが必要なのってこの場面なのね
  final pickedAccentPhrase = audioQuery.accentPhrases[targetAccentPhraseIndex];
  final newAudioQuery = AudioQuery(
    accentPhrases: [pickedAccentPhrase],
    speedScale: audioQuery.speedScale,
    pitchScale: audioQuery.pitchScale,
    intonationScale: audioQuery.intonationScale,
    volumeScale: audioQuery.volumeScale,
    prePhonemeLength: audioQuery.prePhonemeLength,
    postPhonemeLength: audioQuery.postPhonemeLength,
    outputSamplingRate: audioQuery.outputSamplingRate,
    outputStereo: audioQuery.outputStereo,
    kana: audioQuery.kana,
  );
  return newAudioQuery;
}
