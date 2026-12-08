import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/analytics_provider.dart';
import '../../../providers/preferences_provider.dart';
import '../../widgets/kpi_card.dart';

/// Revenue & inventory analytics dashboard powered by `fl_chart`.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  static const _chartPalette = <Color>[
    Color(0xFF0F766E),
    Color(0xFF0284C7),
    Color(0xFFD97706),
    Color(0xFF7C3AED),
    Color(0xFF16A34A),
    Color(0xFFDB2777),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(analyticsSummaryProvider);
    final prefs = ref.watch(preferencesProvider);

    final maxRevenue = summary.dailyRevenueSeries.fold<double>(
      10,
      (prev, item) => math.max(prev, item.revenue),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 116,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              KpiCard(
                title: 'Total Revenue',
                value: StockFormatters.formatCurrency(
                  summary.totalRevenue,
                  symbol: prefs.currencySymbol,
                ),
                icon: const Icon(
                  Icons.attach_money,
                  color: StockFlowTheme.primaryTeal,
                  size: 18,
                ),
              ),
              KpiCard(
                title: 'Gross Profit',
                value: StockFormatters.formatCurrency(
                  summary.totalProfit,
                  symbol: prefs.currencySymbol,
                ),
                accentColor: StockFlowTheme.successGreen,
                icon: const Icon(
                  Icons.trending_up,
                  color: StockFlowTheme.successGreen,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '7-Day Sales Revenue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Daily gross sales total including tax',
                    style: TextStyle(
                      fontSize: 12,
                      color: StockFlowTheme.slateMuted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 210,
                    child: BarChart(
                      BarChartData(
                        maxY: maxRevenue * 1.2,
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 44,
                              getTitlesWidget: (value, meta) => Text(
                                '${prefs.currencySymbol}${value.toInt()}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 ||
                                    idx >= summary.dailyRevenueSeries.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    StockFormatters.formatShortDate(
                                      summary.dailyRevenueSeries[idx].date,
                                    ),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (
                            var i = 0;
                            i < summary.dailyRevenueSeries.length;
                            i++
                          )
                            BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: summary.dailyRevenueSeries[i].revenue,
                                  color: StockFlowTheme.primaryTeal,
                                  width: 18,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Inventory Value by Category',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  if (summary.categoryBreakdown.isEmpty ||
                      summary.inventoryRetailValue <= 0)
                    const Text('Add stocked products to view category split.')
                  else ...[
                    SizedBox(
                      height: 180,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 36,
                          sections: [
                            for (
                              var i = 0;
                              i < summary.categoryBreakdown.length;
                              i++
                            )
                              PieChartSectionData(
                                value: summary.categoryBreakdown[i].inventoryValue,
                                color: _chartPalette[i % _chartPalette.length],
                                title: '',
                                radius: 52,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (var i = 0; i < summary.categoryBreakdown.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: _chartPalette[i % _chartPalette.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${summary.categoryBreakdown[i].category} (${summary.categoryBreakdown[i].productCount} SKUs)',
                              ),
                            ),
                            Text(
                              StockFormatters.formatCurrency(
                                summary.categoryBreakdown[i].inventoryValue,
                                symbol: prefs.currencySymbol,
                              ),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
