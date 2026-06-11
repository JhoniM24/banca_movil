import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/bank_theme.dart';

class ActivityChart extends StatelessWidget {
  const ActivityChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartBankTheme.cardBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                // Muestra días u horas de forma referencial
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0, maxX: 6,
          minY: 0, maxY: 6,
          lineBarsData: [
            LineChartBarData(
              spots: const [
                FlSpot(0, 2),
                FlSpot(1, 1.5),
                FlSpot(2, 4),
                FlSpot(3, 3.5),
                FlSpot(4, 5),
                FlSpot(5, 4.5),
                FlSpot(6, 5.5),
              ],
              isCurved: true,
              color: SmartBankTheme.amberGold,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: SmartBankTheme.amberGold.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}