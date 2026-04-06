import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/ledger_models.dart';
import '../shared/section_card.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  Future<void> _pickMonth(
    BuildContext context,
    WidgetRef ref,
    DateTime value,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('zh', 'CN'),
      helpText: '选择统计月份',
    );
    if (picked != null) {
      ref.read(statsMonthProvider.notifier).setMonth(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(statsMonthProvider);
    final summaryAsync = ref.watch(monthlyStatsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '统计',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(formatMonthLabel(month)),
                onPressed: () => _pickMonth(context, ref, month),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '看清本月的支出结构、趋势和收支对比',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppTheme.inkMuted),
          ),
          const SizedBox(height: 20),
          summaryAsync.when(
            data: (summary) => _StatsContent(summary: summary),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(error.toString()),
          ),
        ],
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: '收支对比', subtitle: '收入、支出和转账会按月聚合'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _MetricBlock(
                      label: '收入',
                      value: formatCurrency(summary.income),
                      tone: AppTheme.pine,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricBlock(
                      label: '支出',
                      value: formatCurrency(summary.expense),
                      tone: AppTheme.coral,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricBlock(
                      label: '结余',
                      value: formatCurrency(summary.net, withSign: true),
                      tone: const Color(0xFF6F809A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 180,
                child: _IncomeExpenseBarChart(summary: summary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: '月度趋势', subtitle: '每天的收入与支出波动会体现在曲线上'),
              const SizedBox(height: 16),
              SizedBox(height: 220, child: _TrendLineChart(summary: summary)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(title: '分类占比', subtitle: '默认按支出分类展示前 5 名'),
              const SizedBox(height: 16),
              if (summary.topCategories.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: Text('这个月还没有支出分类数据。')),
                )
              else ...[
                SizedBox(
                  height: 220,
                  child: _CategoryPieChart(summary: summary),
                ),
                const SizedBox(height: 16),
                ...summary.topCategories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CategoryLegendTile(category: category),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.label,
    required this.value,
    required this.tone,
  });

  final String label;
  final String value;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: tone),
          ),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _IncomeExpenseBarChart extends StatelessWidget {
  const _IncomeExpenseBarChart({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final maxValue = math.max(summary.income, summary.expense).toDouble();
    return BarChart(
      BarChartData(
        maxY: maxValue == 0 ? 100 : maxValue * 1.2,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final labels = ['收入', '支出'];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(labels[value.toInt()]),
                );
              },
            ),
          ),
        ),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: summary.income.toDouble(),
                width: 28,
                color: AppTheme.pine,
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: summary.expense.toDouble(),
                width: 28,
                color: AppTheme.coral,
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendLineChart extends StatelessWidget {
  const _TrendLineChart({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    final maxPoint = summary.trendPoints
        .map((point) => math.max(point.income, point.expense))
        .fold<int>(0, math.max);
    final points = summary.trendPoints;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxPoint == 0 ? 100 : maxPoint * 1.2,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Color(0x1A173027), strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: math.max((points.length / 5).floorToDouble(), 1),
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= points.length) {
                  return const SizedBox.shrink();
                }
                final point = points[index];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('${point.day.day}'),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            color: AppTheme.pine,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].income.toDouble()),
            ],
          ),
          LineChartBarData(
            isCurved: true,
            color: AppTheme.coral,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            spots: [
              for (var i = 0; i < points.length; i++)
                FlSpot(i.toDouble(), points[i].expense.toDouble()),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryPieChart extends StatelessWidget {
  const _CategoryPieChart({required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 44,
        sections: summary.topCategories
            .map(
              (category) => PieChartSectionData(
                color: colorFromInt(category.color),
                value: category.amount.toDouble(),
                radius: 64,
                title: '${(category.share * 100).toStringAsFixed(0)}%',
                titleStyle: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: Colors.white),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CategoryLegendTile extends StatelessWidget {
  const _CategoryLegendTile({required this.category});

  final CategoryBreakdown category;

  @override
  Widget build(BuildContext context) {
    final color = colorFromInt(category.color);
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(category.name)),
        Text(
          formatCurrency(category.amount),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
