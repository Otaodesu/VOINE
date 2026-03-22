import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../audio_query_type/audio_query_type.dart';

class LengthEditCard extends StatelessWidget {
  const LengthEditCard({super.key, required this.accentPhrase, required this.onChanged, required this.onChangeEnd});

  final AccentPhrase accentPhrase;
  final void Function({int? moraIndex, double? newConsonantLength, double? newVowelLength, double? newPauseVowelLength})
  onChanged;
  final void Function() onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Row(
                    // モーラのリストを展開して横に並べる
                    children: List.generate(accentPhrase.moras.length, (moraIndex) {
                      final eachMora = accentPhrase.moras[moraIndex];

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          children: [
                            SizedBox(height: 16),
                            Text(eachMora.text), // 「ア」
                            Expanded(
                              child: Row(
                                children: [
                                  // 子音のスライダー
                                  if (eachMora.consonant != null)
                                    RotatedBox(
                                      quarterTurns: -1,
                                      child: Slider(
                                        activeColor: Colors.lightBlue,
                                        value: eachMora.consonantLength ?? 0.0,
                                        min: 0.000,
                                        max: 0.300,
                                        onChanged: (value) {
                                          onChanged(moraIndex: moraIndex, newConsonantLength: value);
                                        },
                                        onChangeEnd: (_) => onChangeEnd(),
                                      ),
                                    ),

                                  // 母音のスライダー
                                  RotatedBox(
                                    quarterTurns: -1,
                                    child: Slider(
                                      activeColor: Colors.deepOrange,
                                      value: eachMora.vowelLength,
                                      min: 0.000,
                                      max: 0.300,
                                      onChanged: (value) {
                                        onChanged(moraIndex: moraIndex, newVowelLength: value);
                                      },
                                      onChangeEnd: (_) => onChangeEnd(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),

                  // 無音の長さのスライダー
                  if (accentPhrase.pauseMora != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Column(
                        children: [
                          SizedBox(height: 16),
                          Text(accentPhrase.pauseMora?.text ?? '、'), // 「、」
                          Expanded(
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: Slider(
                                value: accentPhrase.pauseMora?.vowelLength ?? 0.0,
                                min: 0.00,
                                max: 1.00,
                                onChanged: (value) {
                                  onChanged(newPauseVowelLength: value);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          color: Colors.black45,
          icon: Icon(Icons.mood_rounded),
          onPressed: () {
            Fluttertoast.showToast(msg: '調声テクニック: まだありません');
          },
        ),
      ],
    );
  }
}
