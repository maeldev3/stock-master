// lib/screens/sales_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({Key? key}) : super(key: key);
  @override State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  SaleType? _filter;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    var sales = state.sales;
    if (_filter != null) sales = sales.where((s) => s.type == _filter).toList();

    final fmtCur = NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: 2);

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Historique', style: TextStyle(
              color: T.ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            Text('${sales.length} opération(s) enregistrée(s)',
              style: const TextStyle(color: T.ink3, fontSize: 12)),
            const SizedBox(height: 14),

            // Summary cards
            Row(children: [
              Expanded(child: _MiniStat(
                  label: "CA aujourd'hui", value: fmtCur.format(state.todaySales), color: T.primary)),
              const SizedBox(width: 10),
              Expanded(child: _MiniStat(
                  label: '7 derniers jours', value: fmtCur.format(state.weekSales), color: T.blue)),
            ]),
            const SizedBox(height: 14),

            // Tab bar
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: T.bgSurface, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: T.divider),
              ),
              child: TabBar(
                controller: _tab,
                indicator: BoxDecoration(
                  gradient: T.primaryGrad, borderRadius: BorderRadius.circular(9)),
                labelColor: Colors.white,
                unselectedLabelColor: T.ink3,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                unselectedLabelStyle: const TextStyle(fontSize: 12),
                dividerColor: Colors.transparent,
                tabs: const [Tab(text: 'Opérations'), Tab(text: 'Analytique')],
              ),
            ),
            const SizedBox(height: 12),
          ]),
        ),

        // Tabs
        Expanded(child: TabBarView(controller: _tab, children: [
          // ─ Operations list ─
          Column(children: [
            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _FilterChip('Tous', null, _filter, (v) => setState(() => _filter = v)),
                  const SizedBox(width: 6),
                  _FilterChip('Ventes', SaleType.sale, _filter, (v) => setState(() => _filter = v), color: T.primary),
                  const SizedBox(width: 6),
                  _FilterChip('Réapprovisionnements', SaleType.restock, _filter, (v) => setState(() => _filter = v), color: T.blue),
                  const SizedBox(width: 6),
                  _FilterChip('Retours', SaleType.return_, _filter, (v) => setState(() => _filter = v), color: T.orange),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            // Group by date
            Expanded(child: sales.isEmpty
              ? _empty()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
                  itemCount: _groupedSales(sales).length,
                  itemBuilder: (_, i) {
                    final group = _groupedSales(sales)[i];
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(children: [
                          Text(group['date'] as String,
                            style: const TextStyle(color: T.ink2, fontWeight: FontWeight.w700, fontSize: 13)),
                          const SizedBox(width: 8),
                          Container(width: 1, height: 12, color: T.divider),
                          const SizedBox(width: 8),
                          Text(fmtCur.format(group['total']),
                            style: const TextStyle(color: T.primary, fontWeight: FontWeight.w600, fontSize: 12)),
                        ]),
                      ),
                      ...(group['records'] as List<SaleRecord>).map((r) => SaleCard(record: r)),
                    ]);
                  },
                )),
          ]),

          // ─ Analytics ─
          ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 80), children: [
            const SizedBox(height: 4),
            const SectionTitle('Ventes par jour'),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
              child: SizedBox(height: 180, child: _AnalyticsChart(data: state.dailySalesChart)),
            ),
            const SizedBox(height: 20),
            const SectionTitle('Répartition par type'),
            const SizedBox(height: 12),
            AppCard(child: Column(children: SaleType.values.map((type) {
              final total = state.sales
                  .where((s) => s.type == type)
                  .fold(0.0, (s, r) => s + r.total);
              final count = state.sales.where((s) => s.type == type).length;
              final color = _typeColor(type);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(children: [
                  Container(width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(7)),
                    child: Icon(_typeIcon(type), size: 14, color: color)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_typeLabel(type), style: const TextStyle(
                        color: T.ink, fontWeight: FontWeight.w600, fontSize: 13)),
                    Text('$count opération(s)',
                        style: const TextStyle(color: T.ink3, fontSize: 11)),
                  ])),
                  Text(total > 0 ? fmtCur.format(total) : '—',
                    style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
                ]),
              );
            }).toList())),
            const SizedBox(height: 20),
            const SectionTitle('Top produits vendus'),
            const SizedBox(height: 12),
            ..._topProducts(state.sales).map((item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: T.bgCard, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: T.divider)),
              child: Row(children: [
                Text(item['rank'].toString(),
                  style: const TextStyle(color: T.ink3, fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item['name'] as String, style: const TextStyle(
                    color: T.ink, fontWeight: FontWeight.w600, fontSize: 13)),
                  Text('${item['qty']} unité(s) vendue(s)',
                      style: const TextStyle(color: T.ink3, fontSize: 11)),
                ])),
                Text(fmtCur.format(item['total']),
                  style: const TextStyle(color: T.primary, fontWeight: FontWeight.w800)),
              ]),
            )),
          ]),
        ])),
      ])),
    );
  }

  List<Map<String, dynamic>> _groupedSales(List<SaleRecord> sales) {
    final groups = <String, Map<String, dynamic>>{};
    for (final r in sales) {
      final key = DateFormat('EEEE d MMMM', 'fr_FR').format(r.date);
      if (!groups.containsKey(key)) {
        groups[key] = {'date': key, 'total': 0.0, 'records': <SaleRecord>[]};
      }
      groups[key]!['total'] = (groups[key]!['total'] as double) + r.total;
      (groups[key]!['records'] as List<SaleRecord>).add(r);
    }
    return groups.values.toList();
  }

  List<Map<String, dynamic>> _topProducts(List<SaleRecord> sales) {
    final map = <String, Map<String, dynamic>>{};
    for (final r in sales.where((s) => s.type == SaleType.sale)) {
      if (!map.containsKey(r.productId)) {
        map[r.productId] = {'name': r.productName, 'qty': 0, 'total': 0.0};
      }
      map[r.productId]!['qty']   = (map[r.productId]!['qty'] as int) + r.quantity;
      map[r.productId]!['total'] = (map[r.productId]!['total'] as double) + r.total;
    }
    final sorted = map.values.toList()
        ..sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return sorted.take(5).toList().asMap().entries
        .map((e) => {...e.value, 'rank': e.key + 1}).toList();
  }

  Color _typeColor(SaleType t) {
    switch (t) {
      case SaleType.sale:       return T.primary;
      case SaleType.restock:    return T.blue;
      case SaleType.return_:    return T.orange;
      case SaleType.adjustment: return T.yellow;
    }
  }

  IconData _typeIcon(SaleType t) {
    switch (t) {
      case SaleType.sale:       return Icons.shopping_cart_rounded;
      case SaleType.restock:    return Icons.add_box_rounded;
      case SaleType.return_:    return Icons.keyboard_return_rounded;
      case SaleType.adjustment: return Icons.tune_rounded;
    }
  }

  String _typeLabel(SaleType t) {
    switch (t) {
      case SaleType.sale:       return 'Ventes';
      case SaleType.restock:    return 'Réapprovisionnements';
      case SaleType.return_:    return 'Retours';
      case SaleType.adjustment: return 'Ajustements';
    }
  }

  Widget _empty() => const Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('📊', style: TextStyle(fontSize: 48)),
      SizedBox(height: 12),
      Text('Aucune opération', style: TextStyle(color: T.ink2, fontSize: 15)),
    ],
  ));
}

class _MiniStat extends StatelessWidget {
  final String label, value; final Color color;
  const _MiniStat({Key? key, required this.label, required this.value, required this.color})
      : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.06), borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withOpacity(0.15))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
      Text(label, style: const TextStyle(color: T.ink3, fontSize: 11)),
    ]),
  );
}

class _FilterChip extends StatelessWidget {
  final String label; final SaleType? type, current;
  final ValueChanged<SaleType?> onTap; final Color? color;
  const _FilterChip(this.label, this.type, this.current, this.onTap, {Key? key, this.color})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final c = color ?? T.ink2;
    final sel = type == current;
    return GestureDetector(
      onTap: () => onTap(sel ? null : type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? c.withOpacity(0.1) : T.bgCard,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: sel ? c : T.divider, width: sel ? 1.5 : 1),
        ),
        child: Text(label, style: TextStyle(
          color: sel ? c : T.ink2, fontSize: 11, fontWeight: sel ? FontWeight.w700 : FontWeight.w400)),
      ),
    );
  }
}

class _AnalyticsChart extends StatelessWidget {
  final List<double> data;
  const _AnalyticsChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final labels = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return DateFormat('E', 'fr_FR').format(d).substring(0,1).toUpperCase();
    });

    return LineChart(LineChartData(
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: T.ink,
          getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
            '${s.y.toStringAsFixed(0)}€',
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
          )).toList(),
        ),
      ),
      gridData: FlGridData(
        show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => const FlLine(color: T.divider, strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 28,
          getTitlesWidget: (v, m) => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(labels[v.toInt()],
              style: const TextStyle(color: T.ink3, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        )),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [LineChartBarData(
        spots: data.asMap().entries
            .map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
        isCurved: true, color: T.primary, barWidth: 3,
        dotData: FlDotData(
          getDotPainter: (s, d, bar, i) => FlDotCirclePainter(
            radius: 4, color: T.primary,
            strokeColor: Colors.white, strokeWidth: 2),
        ),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [T.primary.withOpacity(0.2), T.primary.withOpacity(0)],
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
          ),
        ),
      )],
    ));
  }
}
