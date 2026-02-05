import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ExpenseCharts extends StatelessWidget {
  final Map<String, double> monthlyTotals; // YYYY-MM -> total

  const ExpenseCharts({super.key, required this.monthlyTotals});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final labels = monthlyTotals.keys.toList()..sort(); // oldest -> newest
    final values = labels.map((k) => monthlyTotals[k] ?? 0).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          Card(
            elevation: 0,
            color: cs.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Expense Bar Chart',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 260,
                    child: labels.isEmpty
                        ? Center(child: Text('No data yet', style: TextStyle(color: cs.onSurfaceVariant)))
                        : BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              barTouchData: BarTouchData(enabled: false),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                                ),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final i = value.toInt();
                                      if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(labels[i].substring(5), style: TextStyle(color: cs.onSurfaceVariant)),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(show: true, drawVerticalLine: false),
                              barGroups: List.generate(labels.length, (i) {
                                return BarChartGroupData(
                                  x: i,
                                  barRods: [
                                    BarChartRodData(
                                      toY: values[i],
                                      width: 18,
                                      borderRadius: BorderRadius.circular(6),
                                      color: cs.primary,
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: cs.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Expense Line Chart',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 260,
                    child: labels.isEmpty
                        ? Center(child: Text('No data yet', style: TextStyle(color: cs.onSurfaceVariant)))
                        : LineChart(
                            LineChartData(
                              lineTouchData: LineTouchData(enabled: false),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                                ),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final i = value.toInt();
                                      if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(labels[i].substring(5), style: TextStyle(color: cs.onSurfaceVariant)),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              gridData: FlGridData(show: true, drawVerticalLine: false),
                              minX: 0,
                              maxX: labels.length.toDouble() - 1,
                              lineBarsData: [
                                LineChartBarData(
                                  isCurved: true,
                                  color: cs.secondary,
                                  barWidth: 3,
                                  dotData: FlDotData(show: true),
                                  spots: List.generate(labels.length, (i) => FlSpot(i.toDouble(), values[i])),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
