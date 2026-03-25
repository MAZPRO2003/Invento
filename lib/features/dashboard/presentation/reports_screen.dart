import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:invento/core/theme/app_colors.dart';
import 'package:invento/core/theme/app_text_styles.dart';
import 'package:invento/features/inventory/presentation/providers/inventory_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Reports'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
            Tab(text: 'Yearly'),
            Tab(text: 'Reorder'),
            Tab(text: 'Aging'),
            Tab(text: 'Turnover'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReportView(period: 'Daily'),
          _ReportView(period: 'Weekly'),
          _ReportView(period: 'Monthly'),
          _ReportView(period: 'Yearly'),
          const _ReorderSuggestionsView(),
          const _AgingReportView(),
          const _TurnoverReportView(),
        ],
      ),
    );
  }
}

class _ReportView extends ConsumerWidget {
  final String period;

  const _ReportView({required this.period});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummarySection(period: period),
          const SizedBox(height: 32),
          Text('$period Analytics', style: AppTextStyles.h2),
          const SizedBox(height: 16),
          _AnalyticsChart(period: period),
          const SizedBox(height: 32),
          Text('Top Categories', style: AppTextStyles.h2),
          const SizedBox(height: 16),
          _CategoriesList(),
        ],
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  final String period;

  const _SummarySection({required this.period});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: 'Stock In',
            value: '124',
            color: AppColors.success,
            icon: Icons.arrow_downward,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _SummaryCard(
            title: 'Stock Out',
            value: '86',
            color: AppColors.error,
            icon: Icons.arrow_upward,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: AppTextStyles.h1.copyWith(fontSize: 24)),
          Text(title, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _AnalyticsChart extends StatelessWidget {
  final String period;

  const _AnalyticsChart({required this.period});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const titles = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  if (value.toInt() >= 0 && value.toInt() < titles.length) {
                    return Text(titles[value.toInt()], style: AppTextStyles.caption);
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: const [
                FlSpot(0, 3),
                FlSpot(1, 4),
                FlSpot(2, 3.5),
                FlSpot(3, 5),
                FlSpot(4, 4),
                FlSpot(5, 6),
                FlSpot(6, 5),
              ],
              isCurved: true,
              color: AppColors.primary,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary .withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CategoryTile(name: 'Electronics', count: 45, percentage: 0.6),
        _CategoryTile(name: 'Office Supplies', count: 28, percentage: 0.35),
        _CategoryTile(name: 'Furniture', count: 12, percentage: 0.15),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String name;
  final int count;
  final double percentage;

  const _CategoryTile({
    required this.name,
    required this.count,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: AppTextStyles.bodyLarge),
              Text('$count items', style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: AppColors.border,
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }
}

class _ReorderSuggestionsView extends ConsumerWidget {
  const _ReorderSuggestionsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryProvider);
    final lowStockItems = inventory.where((p) => p.isLowStock).toList();

    if (lowStockItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, size: 64, color: AppColors.success),
            const SizedBox(height: 16),
            Text('All stock levels healthy', style: AppTextStyles.bodyLarge),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: lowStockItems.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final product = lowStockItems[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.error .withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.error .withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.error),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                    Text('SKU: ${product.sku}', style: AppTextStyles.caption),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Level: ${product.quantity}', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
                  Text('Min: ${product.minQuantity}', style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AgingReportView extends ConsumerWidget {
  const _AgingReportView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryProvider);
    final now = DateTime.now();
    
    // Items not updated in 30 days are considered aging
    final agingItems = inventory.where((p) => now.difference(p.updatedAt).inDays > 30).toList();
    agingItems.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));

    if (agingItems.isEmpty) {
      return const Center(child: Text('No aging stock detected!'));
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: 'Run AI Pricing Adjustment',
        child: const Icon(Icons.auto_graph),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: agingItems.length,
        itemBuilder: (context, index) {
          final item = agingItems[index];
          final daysOld = now.difference(item.updatedAt).inDays;
          
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: AppColors.error .withValues(alpha: 0.05),
            child: ListTile(
              leading: Icon(Icons.timer_off_outlined, color: AppColors.error),
              title: Text(item.name, style: AppTextStyles.bodyLarge),
              subtitle: Text('SKU: ${item.sku} • In stock: ${item.quantity}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                   Text('Unmoved for', style: AppTextStyles.caption),
                   Text('$daysOld days', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.error)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TurnoverReportView extends ConsumerWidget {
  const _TurnoverReportView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Inventory Turnover Ratio', style: AppTextStyles.h2),
          const SizedBox(height: 8),
          const Text('A ratio between 4 and 6 is generally considered good.'),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 8,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          const style = TextStyle(color: AppColors.textSecondary, fontSize: 10);
                          switch (value.toInt()) {
                            case 0: return const Text('Q1', style: style);
                            case 1: return const Text('Q2', style: style);
                            case 2: return const Text('Q3', style: style);
                            case 3: return const Text('Q4', style: style);
                            default: return const Text('');
                          }
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, interval: 2, reservedSize: 28),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 2,
                    getDrawingHorizontalLine: (value) => FlLine(color: AppColors.border, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 3.5, color: AppColors.primary, width: 22, borderRadius: BorderRadius.circular(4))]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 4.8, color: AppColors.primary, width: 22, borderRadius: BorderRadius.circular(4))]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 5.2, color: AppColors.success, width: 22, borderRadius: BorderRadius.circular(4))]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 5.9, color: AppColors.success, width: 22, borderRadius: BorderRadius.circular(4))]),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.accentLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.insights, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your turnover ratio is improving! This indicates strong sales and excellent inventory management.',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.accent),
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
