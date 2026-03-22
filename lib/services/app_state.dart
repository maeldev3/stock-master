// lib/services/app_state.dart
import 'package:flutter/material.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  List<Product>    _products = [];
  List<SaleRecord> _sales    = [];
  int  _navIndex  = 0;
  String _search  = '';
  String? _filterCategory;

  List<Product>    get products => _products;
  List<SaleRecord> get sales    => _sales;
  int              get navIndex => _navIndex;
  String           get search   => _search;
  String?          get filterCategory => _filterCategory;

  // ── Filtered lists ─────────────────────────────────────────
  List<Product> get filteredProducts {
    var list = _products;
    if (_filterCategory != null)
      list = list.where((p) => p.categoryId == _filterCategory).toList();
    if (_search.isNotEmpty)
      list = list.where((p) =>
        p.name.toLowerCase().contains(_search.toLowerCase()) ||
        p.barcode.contains(_search) ||
        p.supplier.toLowerCase().contains(_search.toLowerCase())
      ).toList();
    return list;
  }

  List<Product> get alertProducts => _products
      .where((p) => p.alertLevel != AlertLevel.ok)
      .toList()
    ..sort((a, b) => a.alertLevel.index.compareTo(b.alertLevel.index) * -1);

  List<Product> get expiringProducts => _products
      .where((p) => p.expiryDate != null &&
          p.expiryDate!.difference(DateTime.now()).inDays <= 10)
      .toList()
    ..sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

  // ── Stats ──────────────────────────────────────────────────
  double get totalStockValue =>
      _products.fold(0, (s, p) => s + p.stockValue);

  double get todaySales {
    final today = DateTime.now();
    return _sales
        .where((s) => s.type == SaleType.sale &&
            s.date.year == today.year &&
            s.date.month == today.month &&
            s.date.day == today.day)
        .fold(0.0, (s, r) => s + r.total);
  }

  double get weekSales {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return _sales
        .where((s) => s.type == SaleType.sale && s.date.isAfter(cutoff))
        .fold(0.0, (s, r) => s + r.total);
  }

  int get alertCount => alertProducts.length;
  int get outOfStockCount => _products.where((p) => p.stock == 0).length;

  // ── Daily sales for chart (last 7 days) ────────────────────
  List<double> get dailySalesChart {
    final result = List<double>.filled(7, 0);
    for (final s in _sales.where((s) => s.type == SaleType.sale)) {
      final daysAgo = DateTime.now().difference(s.date).inDays;
      if (daysAgo < 7) result[6 - daysAgo] += s.total;
    }
    return result;
  }

  // ── Actions ────────────────────────────────────────────────
  void setNav(int i) { _navIndex = i; notifyListeners(); }
  void setSearch(String v) { _search = v; notifyListeners(); }
  void setFilter(String? cat) { _filterCategory = cat; notifyListeners(); }

  void addProduct(Product p) {
    _products.add(p);
    notifyListeners();
  }

  void updateProduct(Product p) {
    final i = _products.indexWhere((x) => x.id == p.id);
    if (i != -1) { _products[i] = p; notifyListeners(); }
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Product? findByBarcode(String code) =>
      _products.cast<Product?>().firstWhere(
          (p) => p!.barcode == code, orElse: () => null);

  void recordSale(SaleRecord r) {
    _sales.insert(0, r);
    // update stock
    final i = _products.indexWhere((p) => p.id == r.productId);
    if (i != -1) {
      final p = _products[i];
      final newStock = r.type == SaleType.restock
          ? p.stock + r.quantity
          : (p.stock - r.quantity).clamp(0, 99999);
      _products[i] = Product(
        id: p.id, name: p.name, barcode: p.barcode,
        categoryId: p.categoryId, supplier: p.supplier,
        buyPrice: p.buyPrice, sellPrice: p.sellPrice,
        stock: newStock, minStock: p.minStock, maxStock: p.maxStock,
        unit: p.unit, expiryDate: p.expiryDate,
        createdAt: p.createdAt, updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
  }

  void init() {
    _products = buildSampleProducts();
    _sales    = buildSampleSales();
  }
}
