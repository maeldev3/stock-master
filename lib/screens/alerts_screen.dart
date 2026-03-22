// lib/screens/alerts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'products_screen.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({Key? key}) : super(key: key);
  @override State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() { super.initState(); _tab = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final alerts  = state.alertProducts;
    final expiring = state.expiringProducts;
    final oos     = alerts.where((p) => p.alertLevel == AlertLevel.outOfStock).toList();
    final critical = alerts.where((p) => p.alertLevel == AlertLevel.critical).toList();
    final low     = alerts.where((p) => p.alertLevel == AlertLevel.low).toList();

    return Scaffold(
      backgroundColor: T.bg,
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Alertes', style: TextStyle(
              color: T.ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            Text('${alerts.length} produit(s) en alerte',
              style: const TextStyle(color: T.ink3, fontSize: 12)),
            const SizedBox(height: 16),
            // Summary chips
            Row(children: [
              _SummaryChip('Rupture', oos.length, T.red),
              const SizedBox(width: 8),
              _SummaryChip('Critique', critical.length, T.orange),
              const SizedBox(width: 8),
              _SummaryChip('Faible', low.length, T.yellow),
              const SizedBox(width: 8),
              _SummaryChip('Péremption', expiring.length, T.blue),
            ]),
            const SizedBox(height: 16),
            // Tab bar
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: T.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: T.divider),
              ),
              child: TabBar(
                controller: _tab,
                indicator: BoxDecoration(
                  color: T.primary, borderRadius: BorderRadius.circular(9),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: T.ink3,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                unselectedLabelStyle: const TextStyle(fontSize: 12),
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: 'Stock (${alerts.length})'),
                  Tab(text: 'Péremption (${expiring.length})'),
                  Tab(text: 'Rupture (${oos.length})'),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ]),
        ),

        Expanded(child: TabBarView(controller: _tab, children: [
          // ─ Stock alerts ─
          alerts.isEmpty
              ? _EmptyAlerts('✅', 'Tous les stocks sont OK')
              : ListView(padding: const EdgeInsets.symmetric(horizontal: 24), children: [
                  if (oos.isNotEmpty) _AlertGroup('🔴 Rupture de stock', oos, T.red, context),
                  if (critical.isNotEmpty) _AlertGroup('🟠 Stock critique', critical, T.orange, context),
                  if (low.isNotEmpty) _AlertGroup('🟡 Stock faible', low, T.yellow, context),
                  const SizedBox(height: 80),
                ]),

          // ─ Expiry ─
          expiring.isEmpty
              ? _EmptyAlerts('📦', 'Aucun produit en péremption proche')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
                  itemCount: expiring.length,
                  itemBuilder: (_, i) => _ExpiryCard(product: expiring[i]),
                ),

          // ─ Out of stock ─
          oos.isEmpty
              ? _EmptyAlerts('✅', 'Aucune rupture de stock')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 80),
                  itemCount: oos.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                            ProductDetailScreen(product: oos[i]))),
                    child: ProductCard(product: oos[i]),
                  ),
                ),
        ])),
      ])),
    );
  }
}

Widget _AlertGroup(String title, List<Product> products, Color color, BuildContext ctx) =>
  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(width: 3, height: 14, decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(
            color: color, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    ),
    ...products.map((p) => GestureDetector(
      onTap: () => Navigator.push(ctx,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: ProductCard(product: p),
    )),
    const SizedBox(height: 10),
  ]);

class _ExpiryCard extends StatelessWidget {
  final Product product;
  const _ExpiryCard({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final daysLeft = product.expiryDate!.difference(DateTime.now()).inDays;
    final isUrgent = daysLeft <= 3;
    final color    = isUrgent ? T.red : T.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(
            color: product.category.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(product.category.emoji,
              style: const TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(product.name, style: const TextStyle(
            color: T.ink, fontWeight: FontWeight.w700, fontSize: 13),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text('Expire le ${DateFormat('dd/MM/yyyy').format(product.expiryDate!)}',
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Column(children: [
            Text('$daysLeft', style: TextStyle(
              color: color, fontWeight: FontWeight.w800, fontSize: 18)),
            Text('jours', style: TextStyle(color: color, fontSize: 9)),
          ]),
        ),
      ]),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label; final int count; final Color color;
  const _SummaryChip(this.label, this.count, this.color, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.2)),
    ),
    child: Column(children: [
      Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)),
      Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w500)),
    ]),
  );
}

Widget _EmptyAlerts(String emoji, String msg) => Center(
  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Text(emoji, style: const TextStyle(fontSize: 48)),
    const SizedBox(height: 12),
    Text(msg, style: const TextStyle(color: T.ink2, fontSize: 15, fontWeight: FontWeight.w500)),
  ]),
);
