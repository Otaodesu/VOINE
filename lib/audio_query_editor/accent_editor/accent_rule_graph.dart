import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../audio_query_type/audio_query_type.dart';

/// 日本語のアクセント法則に従った折れ線グラフ。本家の挙動を丸パクリしたい
/// LineChartくんはサイズを外側から指定してあげないと壊れやすいっぽい
class AccentRuleGraph extends StatelessWidget {
  final AccentPhrase accentPhrase;

  const AccentRuleGraph({super.key, required this.accentPhrase});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        borderData: FlBorderData(border: Border.all(color: Colors.grey.shade400)),
        gridData: FlGridData(verticalInterval: 1, drawHorizontalLine: false),
        titlesData: FlTitlesData(show: false),
        lineTouchData: LineTouchData(enabled: false),
        lineBarsData: [
          // 線グラフ
          LineChartBarData(
            dotData: FlDotData(show: false),
            isCurved: false,
            barWidth: 2.0,
            color: Theme.of(context).colorScheme.onPrimaryContainer, // 黒
            spots: _calculateAccentRule(moraCount: accentPhrase.moras.length, accent: accentPhrase.accent),
          ),
          // 縦棒
          LineChartBarData(
            dotData: FlDotData(show: false),
            isCurved: false,
            barWidth: 3.0,
            color: Theme.of(context).colorScheme.primary, // ずんだグリーン
            spots: [FlSpot(accentPhrase.accent.toDouble(), 0), FlSpot(accentPhrase.accent.toDouble(), 1)],
          ),
        ],
      ),
    );
  }
}

/// アクセントの型を線グラフで表現するために座標のリストに変換する
/// [accent]の最小の値は1であることに注意！
List<FlSpot> _calculateAccentRule({required final int moraCount, required final int accent}) {
  final zeroOneList = <FlSpot>[];

  for (var i = 1; i <= moraCount; i++) {
    if (i == 1) {
      // 1つめのモーラは自分がアクセント位置ならy座標=1、違うなら0になる
      if (i == accent) {
        zeroOneList.add(FlSpot(i.toDouble(), 1));
      } else {
        zeroOneList.add(FlSpot(i.toDouble(), 0));
      }
    } else {
      // 2つめ以降のモーラは自分かそれより先にアクセント位置があるなら1、手前にあるなら0になる
      if (i <= accent) {
        zeroOneList.add(FlSpot(i.toDouble(), 1));
      } else {
        zeroOneList.add(FlSpot(i.toDouble(), 0));
      }
    }
  }

  return zeroOneList;
}
