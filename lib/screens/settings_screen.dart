// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  StoreType _storeType = StoreType.boutique;
  bool _notifStock = true, _notifExpiry = true, _notifSales = false;
  int _alertThreshold = 5;

  String _storeLabel(StoreType t) {
    switch(t) {
      case StoreType.boutique:     return 'Boutique';
      case StoreType.supermarche:  return 'Supermarché';
      case StoreType.pharmacie:    return 'Pharmacie';
    }
  }

  String _storeEmoji(StoreType t) {
    switch(t) {
      case StoreType.boutique:    return '🛍️';
      case StoreType.supermarche: return '🛒';
      case StoreType.pharmacie:   return '💊';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T.bg,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Paramètres', style: TextStyle(
                color: T.ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              const Text('Configuration du magasin',
                style: TextStyle(color: T.ink3, fontSize: 12)),
              const SizedBox(height: 24),

              // ─ Store card ─
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: T.primaryGrad,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: T.primary.withOpacity(0.3),
                      blurRadius: 16, offset: const Offset(0,6))],
                ),
                child: Column(children: [
                  Row(children: [
                    Text(_storeEmoji(_storeType),
                        style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Mon Magasin', style: TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(_storeLabel(_storeType), style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20)),
                      child: const Text('Actif', style: TextStyle(
                          color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    _StoreStatBadge('12', 'Produits'),
                    const SizedBox(width: 8),
                    _StoreStatBadge('4', 'Alertes'),
                    const SizedBox(width: 8),
                    _StoreStatBadge('14', 'Opérations'),
                  ]),
                ]),
              ),
              const SizedBox(height: 24),

              // ─ Store type ─
              _Section('Type de magasin', children: [
                ...StoreType.values.map((type) => GestureDetector(
                  onTap: () => setState(() => _storeType = type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _storeType == type ? T.primaryLt : T.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _storeType == type ? T.primary : T.divider,
                        width: _storeType == type ? 1.5 : 1),
                    ),
                    child: Row(children: [
                      Text(_storeEmoji(type), style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_storeLabel(type),
                          style: TextStyle(
                            color: _storeType == type ? T.primary : T.ink,
                            fontWeight: _storeType == type ? FontWeight.w700 : FontWeight.w400,
                            fontSize: 14))),
                      if (_storeType == type)
                        const Icon(Icons.check_circle_rounded, color: T.primary, size: 20),
                    ]),
                  ),
                )),
              ]),
              const SizedBox(height: 16),

              // ─ Notifications ─
              _Section('Notifications', children: [
                _Toggle('Alerte stock bas', _notifStock,
                    (v) => setState(() => _notifStock = v),
                    icon: Icons.warning_amber_rounded, color: T.orange),
                const Divider(height: 1, color: T.divider),
                _Toggle('Alerte péremption', _notifExpiry,
                    (v) => setState(() => _notifExpiry = v),
                    icon: Icons.event_rounded, color: T.blue),
                const Divider(height: 1, color: T.divider),
                _Toggle('Résumé des ventes', _notifSales,
                    (v) => setState(() => _notifSales = v),
                    icon: Icons.bar_chart_rounded, color: T.primary),
              ]),
              const SizedBox(height: 16),

              // ─ Alert threshold ─
              _Section('Seuil d\'alerte stock', children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Quantité minimale', style: TextStyle(color: T.ink, fontSize: 14)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: T.primaryLt, borderRadius: BorderRadius.circular(8)),
                        child: Text('$_alertThreshold unités',
                          style: const TextStyle(color: T.primary, fontWeight: FontWeight.w800)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: T.primary,
                        thumbColor: T.primary,
                        inactiveTrackColor: T.bgSurface,
                        overlayColor: T.primary.withOpacity(0.1),
                      ),
                      child: Slider(
                        value: _alertThreshold.toDouble(),
                        min: 1, max: 50, divisions: 49,
                        onChanged: (v) => setState(() => _alertThreshold = v.round()),
                      ),
                    ),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),

              // ─ Actions ─
              _Section('Données', children: [
                _ActionRow('Exporter le stock (CSV)', Icons.download_rounded, T.primary, () =>
                  _snack(context, 'Export CSV généré')),
                const Divider(height: 1, color: T.divider),
                _ActionRow('Sauvegarder les données', Icons.backup_rounded, T.blue, () =>
                  _snack(context, 'Sauvegarde effectuée')),
                const Divider(height: 1, color: T.divider),
                _ActionRow('Réinitialiser le stock', Icons.restart_alt_rounded, T.red, () {}),
              ]),
              const SizedBox(height: 16),

              // ─ App info ─
              _Section('À propos', children: [
                _InfoRow('Version', '1.0.0'),
                const Divider(height: 1, color: T.divider),
                _InfoRow('Développé par', 'StockMaster Inc.'),
                const Divider(height: 1, color: T.divider),
                _InfoRow('Clients', 'Boutique · Supermarché · Pharmacie'),
              ]),
              const SizedBox(height: 80),
            ]),
          ),
        )),
      ]),
    );
  }

  void _snack(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: T.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }
}

Widget _Section(String title, {required List<Widget> children}) =>
  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title.toUpperCase(), style: const TextStyle(
        color: T.ink3, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
    ),
    Container(
      decoration: BoxDecoration(
        color: T.bgCard, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: T.divider)),
      child: Column(children: children),
    ),
  ]);

class _Toggle extends StatelessWidget {
  final String label; final bool value;
  final ValueChanged<bool> onChanged; final IconData icon; final Color color;
  const _Toggle(this.label, this.value, this.onChanged, {Key? key,
      required this.icon, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(children: [
      Container(width: 32, height: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 16, color: color)),
      const SizedBox(width: 12),
      Expanded(child: Text(label,
          style: const TextStyle(color: T.ink, fontSize: 14, fontWeight: FontWeight.w500))),
      Switch(value: value, onChanged: onChanged,
          activeColor: T.primary, materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
    ]),
  );
}

class _ActionRow extends StatelessWidget {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  const _ActionRow(this.label, this.icon, this.color, this.onTap, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          Container(width: 32, height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 16, color: color)),
          const SizedBox(width: 12),
          Expanded(child: Text(label,
              style: TextStyle(color: color == T.red ? T.red : T.ink,
                  fontSize: 14, fontWeight: FontWeight.w500))),
          Icon(Icons.chevron_right_rounded, color: T.ink3, size: 18),
        ]),
      ),
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(children: [
      Text(label, style: const TextStyle(color: T.ink2, fontSize: 13)),
      const Spacer(),
      Text(value, style: const TextStyle(color: T.ink, fontWeight: FontWeight.w600, fontSize: 13)),
    ]),
  );
}

class _StoreStatBadge extends StatelessWidget {
  final String value, label;
  const _StoreStatBadge(this.value, this.label, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(value, style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
    ]),
  ));
}
