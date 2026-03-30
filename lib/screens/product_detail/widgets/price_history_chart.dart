import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/supermarkets.dart';
import '../../../providers/prices/price_provider.dart';
import '../../../shared_widgets/sb_card.dart';

class PriceHistoryChart extends ConsumerStatefulWidget {
  final String productId;

  const PriceHistoryChart({super.key, required this.productId});

  @override
  ConsumerState<PriceHistoryChart> createState() => _PriceHistoryChartState();
}

class _PriceHistoryChartState extends ConsumerState<PriceHistoryChart> {
  final Set<Supermarket> _selectedStores = {
    Supermarket.tesco,
    Supermarket.aldi,
    Supermarket.asda,
  };

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(priceHistoryProvider(widget.productId));
    if (history.isEmpty) return const SizedBox.shrink();

    // Group by supermarket
    final storeData = <Supermarket, List<FlSpot>>{};
    final dateFormat = DateFormat('dd/MM');

    for (final store in _selectedStores) {
      final storePoints = history
          .where((p) => p.supermarket == store)
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      if (storePoints.isNotEmpty) {
        final firstDate = storePoints.first.date;
        storeData[store] = storePoints.map((p) {
          final dayIndex = p.date.difference(firstDate).inDays.toDouble();
          return FlSpot(dayIndex, p.price);
        }).toList();
      }
    }

    if (storeData.isEmpty) return const SizedBox.shrink();

    // Calculate Y range
    double minY = double.infinity;
    double maxY = 0;
    for (final spots in storeData.values) {
      for (final spot in spots) {
        if (spot.y < minY) minY = spot.y;
        if (spot.y > maxY) maxY = spot.y;
      }
    }
    final yPadding = (maxY - minY) * 0.15;
    minY = (minY - yPadding).clamp(0, double.infinity);
    maxY = maxY + yPadding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Price History (30 days)', style: AppTextStyles.heading4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('PREMIUM', style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.deepBlue, fontWeight: FontWeight.w700, fontSize: 9)),
              ),
            ],
          ),
        ),

        // Store toggle chips
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: Supermarket.values.map((store) {
              final isSelected = _selectedStores.contains(store);
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: Text(store.shortName, style: TextStyle(fontSize: 11)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedStores.add(store);
                      } else if (_selectedStores.length > 1) {
                        _selectedStores.remove(store);
                      }
                    });
                  },
                  selectedColor: store.color.withValues(alpha: 0.15),
                  checkmarkColor: store.color,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 8),

        // Chart
        SbCard(
          padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
          child: SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (maxY - minY) / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.divider,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '\u00A3${value.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 10, color: AppColors.textTertiary),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 7,
                      getTitlesWidget: (value, meta) {
                        final firstPoint = history.first;
                        final date = firstPoint.date.add(Duration(days: value.toInt()));
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            dateFormat.format(date),
                            style: const TextStyle(fontSize: 10, color: AppColors.textTertiary),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minY: minY,
                maxY: maxY,
                lineBarsData: storeData.entries.map((entry) {
                  return LineChartBarData(
                    spots: entry.value,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: entry.key.color,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  );
                }).toList(),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final store = storeData.entries.elementAt(spot.barIndex).key;
                        return LineTooltipItem(
                          '${store.shortName}: \u00A3${spot.y.toStringAsFixed(2)}',
                          TextStyle(
                            color: store.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            ),
          ),
        ),

        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          child: Wrap(
            spacing: 16,
            runSpacing: 4,
            children: storeData.keys.map((store) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 3,
                  decoration: BoxDecoration(
                    color: store.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 4),
                Text(store.displayName, style: AppTextStyles.labelSmall),
              ],
            )).toList(),
          ),
        ),
      ],
    );
  }
}
