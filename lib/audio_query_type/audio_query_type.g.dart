// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_query_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Mora _$MoraFromJson(Map<String, dynamic> json) => _Mora(
  text: json['text'] as String,
  consonant: json['consonant'] as String?,
  consonantLength: (json['consonant_length'] as num?)?.toDouble(),
  vowel: json['vowel'] as String,
  vowelLength: (json['vowel_length'] as num).toDouble(),
  pitch: (json['pitch'] as num).toDouble(),
);

Map<String, dynamic> _$MoraToJson(_Mora instance) => <String, dynamic>{
  'text': instance.text,
  'consonant': instance.consonant,
  'consonant_length': instance.consonantLength,
  'vowel': instance.vowel,
  'vowel_length': instance.vowelLength,
  'pitch': instance.pitch,
};

_AccentPhrase _$AccentPhraseFromJson(Map<String, dynamic> json) =>
    _AccentPhrase(
      moras:
          (json['moras'] as List<dynamic>)
              .map((e) => Mora.fromJson(e as Map<String, dynamic>))
              .toList(),
      accent: (json['accent'] as num).toInt(),
      pauseMora:
          json['pause_mora'] == null
              ? null
              : Mora.fromJson(json['pause_mora'] as Map<String, dynamic>),
      isInterrogative: json['is_interrogative'] as bool,
    );

Map<String, dynamic> _$AccentPhraseToJson(_AccentPhrase instance) =>
    <String, dynamic>{
      'moras': instance.moras,
      'accent': instance.accent,
      'pause_mora': instance.pauseMora,
      'is_interrogative': instance.isInterrogative,
    };

_AudioQuery _$AudioQueryFromJson(Map<String, dynamic> json) => _AudioQuery(
  accentPhrases:
      (json['accent_phrases'] as List<dynamic>)
          .map((e) => AccentPhrase.fromJson(e as Map<String, dynamic>))
          .toList(),
  speedScale: (json['speedScale'] as num).toDouble(),
  pitchScale: (json['pitchScale'] as num).toDouble(),
  intonationScale: (json['intonationScale'] as num).toDouble(),
  volumeScale: (json['volumeScale'] as num).toDouble(),
  prePhonemeLength: (json['prePhonemeLength'] as num).toDouble(),
  postPhonemeLength: (json['postPhonemeLength'] as num).toDouble(),
  outputSamplingRate: (json['outputSamplingRate'] as num).toInt(),
  outputStereo: json['outputStereo'] as bool,
  kana: json['kana'] as String,
);

Map<String, dynamic> _$AudioQueryToJson(_AudioQuery instance) =>
    <String, dynamic>{
      'accent_phrases': instance.accentPhrases,
      'speedScale': instance.speedScale,
      'pitchScale': instance.pitchScale,
      'intonationScale': instance.intonationScale,
      'volumeScale': instance.volumeScale,
      'prePhonemeLength': instance.prePhonemeLength,
      'postPhonemeLength': instance.postPhonemeLength,
      'outputSamplingRate': instance.outputSamplingRate,
      'outputStereo': instance.outputStereo,
      'kana': instance.kana,
    };
