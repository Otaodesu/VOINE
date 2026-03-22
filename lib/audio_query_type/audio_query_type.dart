// ignore_for_file: invalid_annotation_target
// https://pub.dev/packages/freezed#disabling-invalid_annotation_target-warning-and-warning-in-generates-files

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'audio_query_type.freezed.dart';
part 'audio_query_type.g.dart';

// AudioQuery型を作り、myAudioQuery.accentPhrases.lengthのように扱えるようにするClass群。Geminiに生成してもらった。
// freezed と json_serializable を使うことで、fromJson/toJsonやtoString、copyWithなどを自動生成する。
// 改造したときは、必ず 'dart run build_runner build --delete-conflicting-outputs' を実行すること

// Moraクラス (モーラ情報を表す)
@freezed
abstract class Mora with _$Mora {
  const factory Mora({
    required String text,
    required String? consonant,
    @JsonKey(name: 'consonant_length') required double? consonantLength,
    required String vowel,
    @JsonKey(name: 'vowel_length') required double vowelLength,
    required double pitch,
  }) = _Mora;

  factory Mora.fromJson(Map<String, dynamic> json) => _$MoraFromJson(json);
}

// AccentPhraseクラス (アクセント句情報を表す)
@freezed
abstract class AccentPhrase with _$AccentPhrase {
  const factory AccentPhrase({
    required List<Mora> moras,
    required int accent,
    @JsonKey(name: 'pause_mora') required Mora? pauseMora,
    @JsonKey(name: 'is_interrogative') required bool isInterrogative,
  }) = _AccentPhrase;

  factory AccentPhrase.fromJson(Map<String, dynamic> json) => _$AccentPhraseFromJson(json);
}

// AudioQueryクラス (全体の構造を表す)
@freezed
abstract class AudioQuery with _$AudioQuery {
  const factory AudioQuery({
    @JsonKey(name: 'accent_phrases') required List<AccentPhrase> accentPhrases,
    required double speedScale,
    required double pitchScale,
    required double intonationScale,
    required double volumeScale,
    required double prePhonemeLength,
    required double postPhonemeLength,
    required int outputSamplingRate,
    required bool outputStereo,
    required String kana,
  }) = _AudioQuery;

  factory AudioQuery.fromJson(Map<String, dynamic> json) => _$AudioQueryFromJson(json);
}

// --- 使用例---
void checkAudioQueryType() {
  const jsonString = '''
    {
        "accent_phrases": [
            {
                "moras": [
                    {
                        "text": "キョ",
                        "consonant": "ky",
                        "consonant_length": 0.13512386,
                        "vowel": "o",
                        "vowel_length": 0.11260741,
                        "pitch": 5.979024
                    },
                    {
                        "text": "オ",
                        "consonant": null,
                        "consonant_length": null,
                        "vowel": "o",
                        "vowel_length": 0.10102179,
                        "pitch": 6.048895
                    },
                    {
                        "text": "ワ",
                        "consonant": "w",
                        "consonant_length": 0.05987209,
                        "vowel": "a",
                        "vowel_length": 0.09553378,
                        "pitch": 5.775944
                    }
                ],
                "accent": 1,
                "pause_mora": null,
                "is_interrogative": false
            },
            {
                "moras": [
                    {
                        "text": "ハ",
                        "consonant": "h",
                        "consonant_length": 0.09416669,
                        "vowel": "a",
                        "vowel_length": 0.08645181,
                        "pitch": 5.6065865
                    },
                    {
                        "text": "レ",
                        "consonant": "r",
                        "consonant_length": 0.035750274,
                        "vowel": "e",
                        "vowel_length": 0.089439355,
                        "pitch": 5.8345914
                    },
                    {
                        "text": "デ",
                        "consonant": "d",
                        "consonant_length": 0.05084079,
                        "vowel": "e",
                        "vowel_length": 0.14279577,
                        "pitch": 5.970788
                    },
                    {
                        "text": "ス",
                        "consonant": "s",
                        "consonant_length": 0.074652575,
                        "vowel": "U",
                        "vowel_length": 0.113135435,
                        "pitch": 0.0
                    }
                ],
                "accent": 2,
                "pause_mora": {
                    "text": "、",
                    "consonant": null,
                    "consonant_length": null,
                    "vowel": "pau",
                    "vowel_length": 0.38060328,
                    "pitch": 0.0
                },
                "is_interrogative": false
            },
            {
                "moras": [
                    {
                        "text": "ア",
                        "consonant": null,
                        "consonant_length": null,
                        "vowel": "a",
                        "vowel_length": 0.178814,
                        "pitch": 5.541234
                    },
                    {
                        "text": "シ",
                        "consonant": "sh",
                        "consonant_length": 0.044174504,
                        "vowel": "I",
                        "vowel_length": 0.075131334,
                        "pitch": 0.0
                    },
                    {
                        "text": "タ",
                        "consonant": "t",
                        "consonant_length": 0.07260111,
                        "vowel": "a",
                        "vowel_length": 0.11170767,
                        "pitch": 6.088499
                    },
                    {
                        "text": "モ",
                        "consonant": "m",
                        "consonant_length": 0.05979722,
                        "vowel": "o",
                        "vowel_length": 0.17552374,
                        "pitch": 5.9886584
                    }
                ],
                "accent": 3,
                "pause_mora": {
                    "text": "、",
                    "consonant": null,
                    "consonant_length": null,
                    "vowel": "pau",
                    "vowel_length": 0.29025805,
                    "pitch": 0.0
                },
                "is_interrogative": false
            },
            {
                "moras": [
                    {
                        "text": "ハ",
                        "consonant": "h",
                        "consonant_length": 0.102033935,
                        "vowel": "a",
                        "vowel_length": 0.0898853,
                        "pitch": 5.5710053
                    },
                    {
                        "text": "レ",
                        "consonant": "r",
                        "consonant_length": 0.03653113,
                        "vowel": "e",
                        "vowel_length": 0.10744362,
                        "pitch": 5.848797
                    },
                    {
                        "text": "ル",
                        "consonant": "r",
                        "consonant_length": 0.042263962,
                        "vowel": "u",
                        "vowel_length": 0.10107373,
                        "pitch": 6.180284
                    },
                    {
                        "text": "カ",
                        "consonant": "k",
                        "consonant_length": 0.0653508,
                        "vowel": "a",
                        "vowel_length": 0.13739784,
                        "pitch": 6.009556
                    },
                    {
                        "text": "ナ",
                        "consonant": "n",
                        "consonant_length": 0.046945296,
                        "vowel": "a",
                        "vowel_length": 0.23183429,
                        "pitch": 5.8110433
                    }
                ],
                "accent": 2,
                "pause_mora": null,
                "is_interrogative": true
            }
        ],
        "speedScale": 1.0,
        "pitchScale": 0.0,
        "intonationScale": 1.0,
        "volumeScale": 1.0,
        "prePhonemeLength": 0.1,
        "postPhonemeLength": 0.1,
        "outputSamplingRate": 24000,
        "outputStereo": false,
        "kana": "キョ'オワ/ハレ'デ_ス、ア_シタ'モ、ハレ'ルカナ？"
    }
  ''';

  // JSON文字列をデコードしてMapにする
  final Map<String, dynamic> jsonMap = jsonDecode(jsonString);

  // MapからAudioQueryオブジェクトを生成
  // fromJsonは自動生成されたものを使う
  final audioQuery = AudioQuery.fromJson(jsonMap);

  // データへのアクセス例
  print('カナ: ${audioQuery.kana}');
  print('アクセント句の数: ${audioQuery.accentPhrases.length}');
  print('最初のアクセント句のモーラ数: ${audioQuery.accentPhrases[0].moras.length}');
  print('最初のモーラのテキスト: ${audioQuery.accentPhrases[0].moras[0].text}');

  // toString()も自動生成されているため、より見やすい出力になります
  print('\nAudioQueryオブジェクト:');
  print(audioQuery);

  // AudioQueryオブジェクトをJSON文字列にエンコード
  // toJson()も自動生成されたものを使う
  final encodedJson = jsonEncode(audioQuery.toJson());
  print('\nエンコードされたJSON:\n$encodedJson');

  // freezedによるcopyWithの使用例（イミュータブルだが変更可能）
  final modifiedQuery = audioQuery.copyWith(speedScale: 1.5, kana: 'テストカナ');
  print('\n変更後の話速: ${modifiedQuery.speedScale}');
  print('変更後のカナ: ${modifiedQuery.kana}');
}
