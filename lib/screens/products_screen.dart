// lib/screens/products_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

// ══════════════════════════════════════════════════════════════
// PRODUCTS LIST
// ══════════════════════════════════════════════════════════════
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Scaffold(
      backgroundColor: T.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddEditProductScreen())),
        backgroundColor: T.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        elevation: 4,
      ),
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Padding(
          padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 20, 24, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Produits', style: TextStyle(
              color: T.ink, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            Text('${state.filteredProducts.length} produit(s)',
              style: const TextStyle(color: T.ink3, fontSize: 12)),
            const SizedBox(height: 14),
            // Search bar
            Container(
              height: 46, decoration: BoxDecoration(
                color: T.bgCard, borderRadius: BorderRadius.circular(12),
                border: Border.all(color: T.divider),
              ),
              child: Row(children: [
                const SizedBox(width: 12),
                const Icon(Icons.search_rounded, color: T.ink3, size: 20),
                const SizedBox(width: 8),
                Expanded(child: TextField(
                  onChanged: (v) => state.setSearch(v),
                  style: const TextStyle(color: T.ink, fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Rechercher produit, code-barres...',
                    hintStyle: TextStyle(color: T.ink3, fontSize: 13),
                    border: InputBorder.none, isDense: true,
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 10),
            // Category filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _CatChip(label: 'Tous', emoji: '🗂️',
                  selected: state.filterCategory == null,
                  onTap: () => state.setFilter(null)),
                ...kCategories.map((c) => Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: _CatChip(
                    label: c.name, emoji: c.emoji,
                    selected: state.filterCategory == c.id,
                    onTap: () => state.setFilter(
                        state.filterCategory == c.id ? null : c.id),
                    color: c.color,
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 14),
          ]),
        )),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
          sliver: state.filteredProducts.isEmpty
              ? SliverToBoxAdapter(child: _empty())
              : SliverList(delegate: SliverChildBuilderDelegate(
                  (ctx, i) {
                    final p = state.filteredProducts[i];
                    return ProductCard(
                      product: p,
                      onTap: () => Navigator.push(ctx,
                          MaterialPageRoute(builder: (_) =>
                              ProductDetailScreen(product: p))),
                    );
                  },
                  childCount: state.filteredProducts.length,
                )),
        ),
      ]),
    );
  }

  Widget _empty() => const Padding(
    padding: EdgeInsets.all(48),
    child: Column(children: [
      Text('🔍', style: TextStyle(fontSize: 48)),
      SizedBox(height: 12),
      Text('Aucun produit trouvé',
          style: TextStyle(color: T.ink2, fontSize: 15)),
    ]),
  );
}

class _CatChip extends StatelessWidget {
  final String label, emoji;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  const _CatChip({Key? key, required this.label, required this.emoji,
      required this.selected, required this.onTap, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final c = color ?? T.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.12) : T.bgCard,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: selected ? c : T.divider,
              width: selected ? 1.5 : 1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
            color: selected ? c : T.ink2,
            fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// PRODUCT DETAIL
// ══════════════════════════════════════════════════════════════
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // Get latest version of the product
    final p = state.products.firstWhere((x) => x.id == product.id,
        orElse: () => product);
    final cat = p.category;

    return Scaffold(
      backgroundColor: T.bg,
      body: CustomScrollView(slivers: [
        // Hero header
        SliverToBoxAdapter(child: Container(
          padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 16, 24, 24),
          decoration: BoxDecoration(
            color: T.bgCard,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
            border: Border(bottom: BorderSide(color: T.divider)),
          ),
          child: Column(children: [
            Row(children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: T.bgSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: T.divider)),
                  child: const Icon(Icons.arrow_back_ios_rounded, size: 16, color: T.ink),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => AddEditProductScreen(product: p))),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: T.primaryLt,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.edit_rounded, size: 18, color: T.primary),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _confirmDelete(context, state),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: T.redLt,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.delete_rounded, size: 18, color: T.red),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: cat.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cat.color.withOpacity(0.25)),
                ),
                child: Center(child: Text(cat.emoji, style: const TextStyle(fontSize: 34))),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name, style: const TextStyle(
                  color: T.ink, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                const SizedBox(height: 3),
                Text(p.supplier, style: const TextStyle(color: T.ink2, fontSize: 12)),
                const SizedBox(height: 6),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: cat.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(cat.name, style: TextStyle(
                      color: cat.color, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  AlertBadge(level: p.alertLevel),
                ]),
              ])),
            ]),
            const SizedBox(height: 20),
            // Barcode
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: T.bgSurface, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.qr_code_scanner_rounded, size: 16, color: T.ink3),
                const SizedBox(width: 8),
                Text(p.barcode, style: const TextStyle(
                  color: T.ink2, fontSize: 13, fontFamily: 'monospace', letterSpacing: 1)),
              ]),
            ),
          ]),
        )),

        // Content
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Stock bar
            const SectionTitle('Niveau de stock'),
            const SizedBox(height: 12),
            AppCard(child: StockBar(product: p)),
            const SizedBox(height: 20),
            // Price / margin
            const SectionTitle('Finances'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _InfoTile(label: "Prix d'achat",
                  value: '${p.buyPrice.toStringAsFixed(2)}€', icon: Icons.arrow_downward_rounded, color: T.blue)),
              const SizedBox(width: 10),
              Expanded(child: _InfoTile(label: 'Prix de vente',
                  value: '${p.sellPrice.toStringAsFixed(2)}€', icon: Icons.arrow_upward_rounded, color: T.primary)),
              const SizedBox(width: 10),
              Expanded(child: _InfoTile(label: 'Marge',
                  value: '${p.margin.toStringAsFixed(1)}%', icon: Icons.percent_rounded, color: T.orange)),
            ]),
            const SizedBox(height: 10),
            AppCard(child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Valeur du stock', style: TextStyle(color: T.ink2, fontSize: 13)),
                Text('${p.stockValue.toStringAsFixed(2)}€',
                  style: const TextStyle(color: T.primary, fontWeight: FontWeight.w800, fontSize: 15)),
              ],
            )),
            if (p.expiryDate != null) ...[
              const SizedBox(height: 20),
              const SectionTitle('Date de péremption'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: T.orangeLt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: T.orange.withOpacity(0.3)),
                ),
                child: Row(children: [
                  const Icon(Icons.event_rounded, color: T.orange),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Expire le ${_fmtDate(p.expiryDate!)}',
                      style: const TextStyle(color: T.orange, fontWeight: FontWeight.w700)),
                    Text('Dans ${p.expiryDate!.difference(DateTime.now()).inDays} jours',
                      style: const TextStyle(color: T.orange, fontSize: 12)),
                  ]),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            // Quick restock button
            _ActionButton(
              label: 'Réapprovisionner',
              icon: Icons.add_box_rounded,
              color: T.blue,
              onTap: () => _showRestockDialog(context, state, p),
            ),
            const SizedBox(height: 10),
            _ActionButton(
              label: 'Enregistrer une vente',
              icon: Icons.shopping_cart_rounded,
              color: T.primary,
              onTap: () => _showSaleDialog(context, state, p),
            ),
            const SizedBox(height: 80),
          ]),
        )),
      ]),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  void _confirmDelete(BuildContext ctx, AppState state) {
    showDialog(context: ctx, builder: (_) => AlertDialog(
      title: const Text('Supprimer ce produit ?'),
      content: Text('${product.name} sera supprimé définitivement.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler')),
        TextButton(onPressed: () {
          state.deleteProduct(product.id);
          Navigator.pop(ctx);
          Navigator.pop(ctx);
        }, child: const Text('Supprimer', style: TextStyle(color: T.red))),
      ],
    ));
  }

  void _showRestockDialog(BuildContext ctx, AppState state, Product p) {
    final ctrl = TextEditingController(text: '10');
    showDialog(context: ctx, builder: (_) => AlertDialog(
      title: Text('Réappro: ${p.name}'),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          labelText: 'Quantité à ajouter', suffixText: 'unités'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: T.blue),
          onPressed: () {
            final qty = int.tryParse(ctrl.text) ?? 0;
            if (qty > 0) {
              state.recordSale(SaleRecord(
                id: const Uuid().v4(), productId: p.id, productName: p.name,
                quantity: qty, unitPrice: p.buyPrice,
                total: 0, type: SaleType.restock,
                date: DateTime.now(), note: 'Réapprovisionnement manuel',
              ));
            }
            Navigator.pop(ctx);
          },
          child: const Text('Confirmer', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));
  }

  void _showSaleDialog(BuildContext ctx, AppState state, Product p) {
    final ctrl = TextEditingController(text: '1');
    showDialog(context: ctx, builder: (_) => AlertDialog(
      title: Text('Vente: ${p.name}'),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: 'Quantité vendue',
          helperText: 'Stock disponible: ${p.stock} ${p.unit}',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: T.primary),
          onPressed: () {
            final qty = int.tryParse(ctrl.text) ?? 0;
            if (qty > 0 && qty <= p.stock) {
              state.recordSale(SaleRecord(
                id: const Uuid().v4(), productId: p.id, productName: p.name,
                quantity: qty, unitPrice: p.sellPrice,
                total: qty * p.sellPrice, type: SaleType.sale,
                date: DateTime.now(),
              ));
            }
            Navigator.pop(ctx);
          },
          child: const Text('Vendre', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));
  }
}

class _InfoTile extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _InfoTile({Key? key, required this.label, required this.value,
      required this.icon, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withOpacity(0.06),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withOpacity(0.15)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(
        color: color, fontWeight: FontWeight.w800, fontSize: 15)),
      Text(label, style: const TextStyle(color: T.ink3, fontSize: 10)),
    ]),
  );
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({Key? key, required this.label, required this.icon,
      required this.color, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 50,
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(
          color: color, fontWeight: FontWeight.w700, fontSize: 14)),
      ]),
    ),
  );
}

// ══════════════════════════════════════════════════════════════
// ADD / EDIT PRODUCT
// ══════════════════════════════════════════════════════════════
class AddEditProductScreen extends StatefulWidget {
  final Product? product;
  const AddEditProductScreen({Key? key, this.product}) : super(key: key);

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _name, _barcode, _supplier,
      _buyPrice, _sellPrice, _stock, _minStock, _unit;
  String _categoryId = 'food';

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name      = TextEditingController(text: p?.name ?? '');
    _barcode   = TextEditingController(text: p?.barcode ?? '');
    _supplier  = TextEditingController(text: p?.supplier ?? '');
    _buyPrice  = TextEditingController(text: p?.buyPrice.toStringAsFixed(2) ?? '');
    _sellPrice = TextEditingController(text: p?.sellPrice.toStringAsFixed(2) ?? '');
    _stock     = TextEditingController(text: p?.stock.toString() ?? '0');
    _minStock  = TextEditingController(text: p?.minStock.toString() ?? '5');
    _unit      = TextEditingController(text: p?.unit ?? 'unité');
    _categoryId= p?.categoryId ?? 'food';
  }

  @override
  void dispose() {
    for (final c in [_name, _barcode, _supplier, _buyPrice, _sellPrice, _stock, _minStock, _unit])
      c.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    final p = Product(
      id: widget.product?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      barcode: _barcode.text.trim(),
      categoryId: _categoryId,
      supplier: _supplier.text.trim(),
      buyPrice: double.tryParse(_buyPrice.text) ?? 0,
      sellPrice: double.tryParse(_sellPrice.text) ?? 0,
      stock: int.tryParse(_stock.text) ?? 0,
      minStock: int.tryParse(_minStock.text) ?? 5,
      unit: _unit.text.trim(),
      createdAt: widget.product?.createdAt,
    );
    if (widget.product == null) state.addProduct(p);
    else state.updateProduct(p);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      backgroundColor: T.bg,
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier produit' : 'Nouveau produit'),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: T.bgSurface, borderRadius: BorderRadius.circular(10), border: Border.all(color: T.divider)),
            child: const Icon(Icons.arrow_back_ios_rounded, size: 16, color: T.ink),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _save,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(gradient: T.primaryGrad, borderRadius: BorderRadius.circular(10)),
                child: const Text('Sauver', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          // Category selector
          const Text('Catégorie', style: TextStyle(color: T.ink2, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: kCategories.map((cat) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => setState(() => _categoryId = cat.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: _categoryId == cat.id ? cat.color.withOpacity(0.12) : T.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _categoryId == cat.id ? cat.color : T.divider,
                        width: _categoryId == cat.id ? 1.5 : 1),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(cat.name, style: TextStyle(
                      color: _categoryId == cat.id ? cat.color : T.ink2,
                      fontSize: 11, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            )).toList()),
          ),
          const SizedBox(height: 20),
          _field(_name, 'Nom du produit *', Icons.label_rounded, required: true),
          const SizedBox(height: 12),
          _field(_barcode, 'Code-barres *', Icons.qr_code_rounded, required: true,
              keyboard: TextInputType.number,
              suffix: IconButton(
                icon: const Icon(Icons.document_scanner_rounded, color: T.primary),
                onPressed: () {
                  // Scanner integration point
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Scanner disponible sur appareil physique'),
                    backgroundColor: T.primary,
                  ));
                },
              )),
          const SizedBox(height: 12),
          _field(_supplier, 'Fournisseur', Icons.business_rounded),
          const SizedBox(height: 12),
          _field(_unit, 'Unité (pièce, kg, L...)', Icons.straighten_rounded),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _field(_buyPrice, "Prix d'achat (€)", Icons.arrow_downward_rounded,
                keyboard: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(child: _field(_sellPrice, 'Prix de vente (€)', Icons.arrow_upward_rounded,
                keyboard: TextInputType.number)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _field(_stock, 'Stock actuel', Icons.inventory_rounded,
                keyboard: TextInputType.number)),
            const SizedBox(width: 10),
            Expanded(child: _field(_minStock, 'Stock minimum', Icons.warning_rounded,
                keyboard: TextInputType.number)),
          ]),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: _save,
            child: Container(
              height: 54, decoration: BoxDecoration(
                gradient: T.primaryGrad, borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: T.primary.withOpacity(0.3),
                    blurRadius: 12, offset: const Offset(0,4))],
              ),
              child: Center(child: Text(
                isEdit ? '✓  Mettre à jour' : '+ Créer le produit',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
            ),
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon, {
    bool required = false, TextInputType? keyboard, Widget? suffix}) =>
      TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        style: const TextStyle(color: T.ink, fontSize: 14),
        validator: required ? (v) => (v == null || v.isEmpty) ? 'Champ requis' : null : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: T.ink3, fontSize: 13),
          prefixIcon: Icon(icon, size: 18, color: T.ink3),
          suffixIcon: suffix,
          filled: true, fillColor: T.bgCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: T.divider)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: T.divider)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: T.primary, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      );
}
