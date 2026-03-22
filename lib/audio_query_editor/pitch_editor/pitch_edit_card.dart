import 'package:flutter/material.dart';
import '../../audio_query_type/audio_query_type.dart';

Widget pitchEditCard({
  required final AccentPhrase accentPhrase,
  required final void Function({required int moraIndex, required double newPitch}) onPitchChanged,
  required final void Function() onPitchChangeEnd,
  required final void Function({required int moraIndex}) onKanaLabelPressed,
}) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: List.generate(accentPhrase.moras.length, (moraIndex) {
          final mora = accentPhrase.moras[moraIndex];
          final isVoiced = mora.pitch > 0.0; // 有声か無声化状態か

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                InkWell(
                  onTap: () => onKanaLabelPressed(moraIndex: moraIndex),
                  child: Container(
                    height: 36,
                    width: 48,
                    alignment: Alignment.bottomCenter,
                    child: Text(mora.text), // 「ア」とか「シュ」とか
                  ),
                ),

                Expanded(
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: Slider(
                      min: 3.00,
                      max: 6.50,
                      value: isVoiced ? mora.pitch : 3.0, // 無声の場合は最小値に
                      onChanged: isVoiced
                          ? (newPitch) {
                              onPitchChanged(moraIndex: moraIndex, newPitch: newPitch);
                            }
                          : null, // 無声の場合は無効
                      onChangeEnd: (_) => onPitchChangeEnd(),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    ),
  );
}
