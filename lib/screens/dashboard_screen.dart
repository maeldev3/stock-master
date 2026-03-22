// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'products_screen.dart';
import 'alerts_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final fmtCur = NumberFormat.currency(locale: 'fr_FR', symbol: '€', decimalDigits: 0);

    return Scaffold(
      backgroundColor: T.bg,
      body: CustomScrollView(slivers: [
        // ─── App bar ───────────────────────────────────────────
        SliverToBoxAdapter(child: Container(
          padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 20, 24, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Tableau de bord', style: TextStyle(
                  color: T.ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                Text(DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now()),
                  style: const TextStyle(color: T.ink3, fontSize: 12)),
              ]),
              const Spacer(),
              // Store type badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: T.primaryGrad,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: T.primary.withOpacity(0.3),
                      blurRadius: 8, offset: const Offset(0,3))],
                ),
                child: const Row(children: [
                  Text('🏪', style: TextStyle(fontSize: 14)),
                  SizedBox(width: 5),
                  Text('Mon Magasin', style: TextStyle(
                    color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
            const SizedBox(height: 20),
          ]),
        )),

        // ─── Stats row ─────────────────────────────────────────
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            Row(children: [
              Expanded(child: StatCard(
                value: fmtCur.format(state.todaySales),
                label: "CA aujourd'hui",
                icon: Icons.trending_up_rounded,
                color: T.primary,
                sub: 'Semaine: ${fmtCur.format(state.weekSales)}',
              )),
              const SizedBox(width: 12),
              Expanded(child: StatCard(
                value: fmtCur.format(state.totalStockValue),
                label: 'Valeur stock',
                icon: Icons.inventory_2_rounded,
                color: T.blue,
              )),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: StatCard(
                value: state.alertCount.toString(),
                label: 'Alertes stock',
                icon: Icons.warning_rounded,
                color: state.alertCount > 0 ? T.orange : T.primary,
                sub: '${state.outOfStockCount} rupture(s)',
              )),
              const SizedBox(width: 12),
              Expanded(child: StatCard(
                value: state.products.length.toString(),
                label: 'Produits',
                icon: Icons.category_rounded,
                color: T.blue,
                sub: '${kCategories.length} catégories',
              )),
            ]),
            const SizedBox(height: 24),
          ]),
        )),

        // ─── Sales chart ───────────────────────────────────────
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle('Ventes — 7 derniers jours'),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 8),
              child: SizedBox(
                height: 160,
                child: _SalesChart(data: state.dailySalesChart),
              ),
            ),
            const SizedBox(height: 24),
          ]),
        )),

        // ─── Alerts preview ────────────────────────────────────
        if (state.alertProducts.isNotEmpty) ...[
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              SectionTitle('⚠️ Alertes stock',
                  action: 'Voir tout', onAction: () =>
                      context.read<AppState>().setNav(3)),
              const SizedBox(height: 12),
              ...state.alertProducts.take(3).map((p) => GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
                child: _AlertRow(product: p),
              )),
              const SizedBox(height: 24),
            ]),
          )),
        ],

        // ─── Recent sales ──────────────────────────────────────
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            SectionTitle('Activité récente',
                action: 'Voir tout', onAction: () =>
                    context.read<AppState>().setNav(4)),
            const SizedBox(height: 12),
            ...state.sales.take(5).map((s) => SaleCard(record: s)),
            const SizedBox(height: 100),
          ]),
        )),
      ]),
    );
  }
}

class _SalesChart extends StatelessWidget {
  final List<double> data;
  const _SalesChart({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final days = ['L','M','M','J','V','S','D'];
    final now = DateTime.now();
    final labels = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return DateFormat('E', 'fr_FR').format(d).substring(0,1).toUpperCase();
    });

    return BarChart(BarChartData(
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          tooltipBgColor: T.ink,
          getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
            '${rod.toY.toStringAsFixed(0)}€',
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
      ),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(
          showTitles: true, reservedSize: 28,
          getTitlesWidget: (v, m) => Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(labels[v.toInt()],
              style: const TextStyle(color: T.ink3, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        )),
      ),
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(color: T.divider, strokeWidth: 1),
      ),
      barGroups: data.asMap().entries.map((e) => BarChartGroupData(
        x: e.key,
        barRods: [BarChartRodData(
          toY: e.value,
          width: 22,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          gradient: LinearGradient(
            colors: e.key == 6
                ? [T.primary, T.accent]
                : [T.primary.withOpacity(0.5), T.accent.withOpacity(0.5)],
            begin: Alignment.bottomCenter, end: Alignment.topCenter,
          ),
        )],
      )).toList(),
    ));
  }
}

class _AlertRow extends StatelessWidget {
  final Product product;
  const _AlertRow({Key? key, required this.product}) : super(key: key);

  Color get _color {
    switch (product.alertLevel) {
      case AlertLevel.outOfStock: return T.red;
      case AlertLevel.critical:   return T.orange;
      case AlertLevel.low:        return T.yellow;
      case AlertLevel.ok:         return T.primary;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: _color.withOpacity(0.04),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _color.withOpacity(0.25)),
    ),
    child: Row(children: [
      Text(product.category.emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.name, style: const TextStyle(
              color: T.ink, fontWeight: FontWeight.w600, fontSize: 13),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('Stock: ${product.stock} ${product.unit} '
              '(min: ${product.minStock})',
            style: TextStyle(color: _color, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      )),
      AlertBadge(level: product.alertLevel),
    ]),
  );
}
