import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../models/memo_model.dart';

class EmotionStatsPage extends StatefulWidget {
  const EmotionStatsPage({super.key});
  @override
  State<EmotionStatsPage> createState() => _EmotionStatsPageState();
}

class _EmotionStatsPageState extends State<EmotionStatsPage> {
  List<MemoModel> _weekMemos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final uid = context.read<AuthProvider>().user!.id!;
    final end = DateTime.now();
    final start = end.subtract(const Duration(days: 6));
    _weekMemos = await DatabaseService.getMemosInRange(
      uid,
      DateTime(start.year, start.month, start.day),
      DateTime(end.year, end.month, end.day, 23, 59, 59),
    );
    setState(() => _loading = false);
  }

  int _count(int score) =>
      _weekMemos.where((m) => m.sentimentScore == score).length;
  int get _total => _weekMemos.length;

  List<FlSpot> _buildSpots() {
    final now = DateTime.now();
    final spots = <FlSpot>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final memos = _weekMemos
          .where(
            (m) =>
                m.createdAt.year == day.year &&
                m.createdAt.month == day.month &&
                m.createdAt.day == day.day,
          )
          .toList();
      final avg = memos.isEmpty
          ? 0.0
          : memos.map((m) => m.sentimentScore).reduce((a, b) => a + b) /
                memos.length;
      spots.add(FlSpot((6 - i).toDouble(), avg));
    }
    return spots;
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('情绪统计'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _total == 0
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.mood, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 12),
                  Text(
                    '近7天暂无数据',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '情绪分布（近7天）',
                      style: Theme.of(c).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: Row(
                        children: [
                          Expanded(child: _buildPieChart()),
                          const SizedBox(width: 20),
                          _buildLegend(),
                        ],
                      ),
                    ),
                    const Divider(height: 40),
                    Text(
                      '每日情绪趋势',
                      style: Theme.of(c).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(height: 200, child: _buildLineChart()),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPieChart() {
    final sections = [
      if (_count(1) > 0)
        PieChartSectionData(
          value: _count(1).toDouble(),
          title: '${((_count(1) / _total) * 100).toStringAsFixed(0)}%',
          color: Colors.green,
          radius: 55,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      if (_count(0) > 0)
        PieChartSectionData(
          value: _count(0).toDouble(),
          title: '${((_count(0) / _total) * 100).toStringAsFixed(0)}%',
          color: Colors.grey,
          radius: 55,
          titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      if (_count(-1) > 0)
        PieChartSectionData(
          value: _count(-1).toDouble(),
          title: '${((_count(-1) / _total) * 100).toStringAsFixed(0)}%',
          color: Colors.redAccent,
          radius: 55,
          titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
        ),
    ];
    return PieChart(
      PieChartData(sections: sections, centerSpaceRadius: 20, sectionsSpace: 3),
    );
  }

  Widget _buildLegend() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _legendItem('😊 正向', Colors.green, _count(1)),
        const SizedBox(height: 8),
        _legendItem('😐 中性', Colors.grey, _count(0)),
        const SizedBox(height: 8),
        _legendItem('😞 负向', Colors.redAccent, _count(-1)),
      ],
    );
  }

  Widget _legendItem(String label, Color color, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text('$label: $count条'),
      ],
    );
  }

  Widget _buildLineChart() {
    final spots = _buildSpots();
    final days = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      return DateFormat('MM/dd').format(d);
    });
    return LineChart(
      LineChartData(
        minY: -1.2,
        maxY: 1.2,
        gridData: FlGridData(show: true, horizontalInterval: 0.5),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= days.length) return const Text('');
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(days[i], style: const TextStyle(fontSize: 10)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (v, _) {
                if (v == -1)
                  return const Text(
                    '-1',
                    style: TextStyle(fontSize: 10, color: Colors.redAccent),
                  );
                if (v == 0)
                  return const Text(
                    '0',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  );
                if (v == 1)
                  return const Text(
                    '+1',
                    style: TextStyle(fontSize: 10, color: Colors.green),
                  );
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) {
              return touched
                  .map(
                    (t) => LineTooltipItem(
                      t.y.toStringAsFixed(2),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                  .toList();
            },
          ),
        ),
      ),
    );
  }
}
