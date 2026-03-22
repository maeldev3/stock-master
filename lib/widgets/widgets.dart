// lib/widgets/widgets.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'package:intl/intl.dart';

// ── Card shell ─────────────────────────────────────────────────
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  const AppCard({Key? key, required this.child, this.padding,
      this.radius = 16, this.onTap, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? T.bgCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: T.divider),
        boxShadow: const [BoxShadow(color: T.shadow, blurRadius: 8, offset: Offset(0,2))],
      ),
      child: child,
    ),
  );
}

// ── Stat card ──────────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  final Color? bgColor;
  final String? sub;
  const StatCard({Key? key, required this.value, required this.label,
      required this.icon, required this.color, this.bgColor, this.sub})
      : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: T.bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: T.divider),
      boxShadow: const [BoxShadow(color: T.shadow, blurRadius: 8, offset: Offset(0,2))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: bgColor ?? color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      const SizedBox(height: 10),
      Text(value, style: TextStyle(
        color: color, fontWeight: FontWeight.w800,
        fontSize: 22, letterSpacing: -0.5)),
      Text(label, style: const TextStyle(color: T.ink2, fontSize: 11, fontWeight: FontWeight.w500)),
      if (sub != null) ...[
        const SizedBox(height: 2),
        Text(sub!, style: const TextStyle(color: T.ink3, fontSize: 10)),
      ],
    ]),
  );
}

// ── Alert badge ────────────────────────────────────────────────
class AlertBadge extends StatelessWidget {
  final AlertLevel level;
  const AlertBadge({Key? key, required this.level}) : super(key: key);

  Color get _color {
    switch (level) {
      case AlertLevel.outOfStock: return T.red;
      case AlertLevel.critical:   return T.orange;
      case AlertLevel.low:        return T.yellow;
      case AlertLevel.ok:         return T.primary;
    }
  }

  String get _label {
    switch (level) {
      case AlertLevel.outOfStock: return 'Rupture';
      case AlertLevel.critical:   return 'Critique';
      case AlertLevel.low:        return 'Faible';
      case AlertLevel.ok:         return 'OK';
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: _color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _color.withOpacity(0.3)),
    ),
    child: Text(_label, style: TextStyle(
      color: _color, fontSize: 10, fontWeight: FontWeight.w700)),
  );
}

// ── Product row card ───────────────────────────────────────────
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  const ProductCard({Key? key, required this.product, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cat = product.category;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: T.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: product.alertLevel != AlertLevel.ok
                ? _alertColor(product.alertLevel).withOpacity(0.3)
                : T.divider,
          ),
          boxShadow: const [BoxShadow(color: T.shadow, blurRadius: 6, offset: Offset(0,2))],
        ),
        child: Row(children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: cat.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cat.color.withOpacity(0.2)),
            ),
            child: Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(child: Text(product.name,
                  style: const TextStyle(color: T.ink, fontWeight: FontWeight.w700, fontSize: 14),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (product.alertLevel != AlertLevel.ok)
                  AlertBadge(level: product.alertLevel),
              ]),
              const SizedBox(height: 3),
              Text(product.supplier,
                style: const TextStyle(color: T.ink3, fontSize: 11)),
              const SizedBox(height: 6),
              Row(children: [
                _stockChip(product),
                const SizedBox(width: 8),
                Text('${product.sellPrice.toStringAsFixed(2)}€',
                  style: const TextStyle(color: T.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                const Spacer(),
                Text('Marge ${product.margin.toStringAsFixed(0)}%',
                  style: const TextStyle(color: T.ink3, fontSize: 10)),
              ]),
            ],
          )),
        ]),
      ),
    );
  }

  Color _alertColor(AlertLevel l) {
    switch (l) {
      case AlertLevel.outOfStock: return T.red;
      case AlertLevel.critical:   return T.orange;
      case AlertLevel.low:        return T.yellow;
      case AlertLevel.ok:         return T.primary;
    }
  }

  Widget _stockChip(Product p) {
    final color = _alertColor(p.alertLevel);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text('${p.stock} ${p.unit}',
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

// ── Sale record row ────────────────────────────────────────────
class SaleCard extends StatelessWidget {
  final SaleRecord record;
  const SaleCard({Key? key, required this.record}) : super(key: key);

  Color get _typeColor {
    switch (record.type) {
      case SaleType.sale:       return T.primary;
      case SaleType.restock:    return T.blue;
      case SaleType.return_:    return T.orange;
      case SaleType.adjustment: return T.yellow;
    }
  }

  IconData get _typeIcon {
    switch (record.type) {
      case SaleType.sale:       return Icons.shopping_cart_rounded;
      case SaleType.restock:    return Icons.add_box_rounded;
      case SaleType.return_:    return Icons.keyboard_return_rounded;
      case SaleType.adjustment: return Icons.tune_rounded;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: T.bgCard, borderRadius: BorderRadius.circular(12),
      border: Border.all(color: T.divider),
    ),
    child: Row(children: [
      Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: _typeColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(_typeIcon, size: 18, color: _typeColor),
      ),
      const SizedBox(width: 10),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(record.productName,
            style: const TextStyle(color: T.ink, fontWeight: FontWeight.w600, fontSize: 13),
            maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${record.typeLabel} · ${record.quantity} unité(s)',
            style: const TextStyle(color: T.ink3, fontSize: 11)),
        ],
      )),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        if (record.total > 0)
          Text('+${record.total.toStringAsFixed(2)}€',
            style: const TextStyle(color: T.primary, fontWeight: FontWeight.w700, fontSize: 13)),
        Text(DateFormat('HH:mm').format(record.date),
          style: const TextStyle(color: T.ink3, fontSize: 10)),
      ]),
    ]),
  );
}

// ── Section title ──────────────────────────────────────────────
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {Key? key, this.action, this.onAction}) : super(key: key);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: const TextStyle(
        color: T.ink, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Text(action!, style: const TextStyle(
            color: T.primary, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
    ],
  );
}

// ── Stock progress bar ─────────────────────────────────────────
class StockBar extends StatelessWidget {
  final Product product;
  const StockBar({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ratio = (product.stock / product.maxStock).clamp(0.0, 1.0);
    Color color;
    if (product.alertLevel == AlertLevel.outOfStock) color = T.red;
    else if (product.alertLevel == AlertLevel.critical) color = T.orange;
    else if (product.alertLevel == AlertLevel.low) color = T.yellow;
    else color = T.primary;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('${product.stock} / ${product.maxStock} ${product.unit}',
          style: const TextStyle(color: T.ink2, fontSize: 12)),
        Text('${(ratio * 100).toStringAsFixed(0)}%',
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: ratio, minHeight: 8,
          backgroundColor: T.bgSurface,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ),
    ]);
  }
}
