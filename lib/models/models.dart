// lib/models/models.dart
import 'package:flutter/material.dart';

enum StoreType { boutique, supermarche, pharmacie }
enum AlertLevel { ok, low, critical, outOfStock }
enum SaleType { sale, restock, adjustment, return_ }

class Category {
  final String id, name, emoji;
  final Color color;
  const Category({required this.id, required this.name,
      required this.emoji, required this.color});
}

final List<Category> kCategories = [
  const Category(id: 'food',    name: 'Alimentation', emoji: '🛒', color: Color(0xFF0D7B5F)),
  const Category(id: 'hygiene', name: 'Hygiène',      emoji: '🧴', color: Color(0xFF3B82F6)),
  const Category(id: 'pharma',  name: 'Pharmacie',    emoji: '💊', color: Color(0xFFEF4444)),
  const Category(id: 'tech',    name: 'High-Tech',    emoji: '📱', color: Color(0xFF8B5CF6)),
  const Category(id: 'textile', name: 'Textile',      emoji: '👕', color: Color(0xFFEC4899)),
  const Category(id: 'home',    name: 'Maison',       emoji: '🏠', color: Color(0xFFEAB308)),
  const Category(id: 'drink',   name: 'Boissons',     emoji: '🍶', color: Color(0xFF06B6D4)),
  const Category(id: 'other',   name: 'Autre',        emoji: '📦', color: Color(0xFF6B7280)),
];

class Product {
  final String id;
  String name, barcode, categoryId, supplier, unit;
  double buyPrice, sellPrice;
  int stock, minStock, maxStock;
  DateTime? expiryDate;
  DateTime createdAt;
  DateTime updatedAt;

  Product({
    required this.id, required this.name, required this.barcode,
    required this.categoryId, required this.supplier,
    required this.buyPrice, required this.sellPrice,
    required this.stock, required this.minStock, this.maxStock = 500,
    this.unit = 'unité', this.expiryDate,
    DateTime? createdAt, DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  AlertLevel get alertLevel {
    if (stock == 0) return AlertLevel.outOfStock;
    if (stock <= minStock ~/ 2) return AlertLevel.critical;
    if (stock <= minStock) return AlertLevel.low;
    return AlertLevel.ok;
  }

  Category get category =>
      kCategories.firstWhere((c) => c.id == categoryId,
          orElse: () => kCategories.last);

  double get margin =>
      sellPrice > 0 ? ((sellPrice - buyPrice) / sellPrice) * 100 : 0;

  double get stockValue => stock * buyPrice;
}

class SaleRecord {
  final String id, productId, productName;
  final int quantity;
  final double unitPrice, total;
  final SaleType type;
  final DateTime date;
  final String note;

  const SaleRecord({
    required this.id, required this.productId, required this.productName,
    required this.quantity, required this.unitPrice, required this.total,
    required this.type, required this.date, this.note = '',
  });

  String get typeLabel {
    switch (type) {
      case SaleType.sale:       return 'Vente';
      case SaleType.restock:    return 'Réapprovisionnement';
      case SaleType.adjustment: return 'Ajustement';
      case SaleType.return_:    return 'Retour';
    }
  }
}

// ── Sample data ──────────────────────────────────────────────
List<Product> buildSampleProducts() {
  final now = DateTime.now();
  return [
    Product(id:'p1', name:'Coca-Cola 33cl x24',   barcode:'5449000000996', categoryId:'drink',   supplier:'Coca-Cola France', buyPrice:12.50, sellPrice:18.90, stock:48,  minStock:12, unit:'pack'),
    Product(id:'p2', name:'Eau Evian 1.5L x6',    barcode:'3068320116134', categoryId:'drink',   supplier:'Danone',           buyPrice:3.20,  sellPrice:4.50,  stock:6,   minStock:10, unit:'pack'),
    Product(id:'p3', name:'Doliprane 1000mg x8',  barcode:'3400936018303', categoryId:'pharma',  supplier:'Sanofi',           buyPrice:2.10,  sellPrice:3.30,  stock:0,   minStock:20, unit:'boîte'),
    Product(id:'p4', name:'Gel Hydroalcoolique',   barcode:'3760243481077', categoryId:'hygiene', supplier:'Henkel',           buyPrice:1.80,  sellPrice:3.50,  stock:3,   minStock:15, unit:'flacon'),
    Product(id:'p5', name:'T-Shirt Homme M',       barcode:'2034567891234', categoryId:'textile', supplier:'H&M Wholesale',    buyPrice:5.00,  sellPrice:14.90, stock:22,  minStock:8,  unit:'pièce'),
    Product(id:'p6', name:'Café Senseo x36',       barcode:'8711000361580', categoryId:'food',    supplier:'Douwe Egberts',    buyPrice:4.50,  sellPrice:6.90,  stock:144, minStock:30, unit:'boîte'),
    Product(id:'p7', name:'Beurre Président 250g', barcode:'3057640170051', categoryId:'food',    supplier:'Lactalis',         buyPrice:1.60,  sellPrice:2.40,  stock:7,   minStock:20, unit:'pièce',
        expiryDate: now.add(const Duration(days: 8))),
    Product(id:'p8', name:'Amoxicilline 500mg',    barcode:'3400935963906', categoryId:'pharma',  supplier:'Sandoz',           buyPrice:4.20,  sellPrice:6.80,  stock:15,  minStock:10, unit:'boîte'),
    Product(id:'p9', name:'Lessive Ariel 3kg',     barcode:'8001841652863', categoryId:'hygiene', supplier:'P&G',              buyPrice:7.90,  sellPrice:13.50, stock:31,  minStock:12, unit:'kg'),
    Product(id:'p10',name:'iPhone 15 Case',        barcode:'4895224403807', categoryId:'tech',    supplier:'Belkin',           buyPrice:8.00,  sellPrice:24.90, stock:2,   minStock:5,  unit:'pièce'),
    Product(id:'p11',name:'Jambon Serrano 100g',   barcode:'8410032903013', categoryId:'food',    supplier:'Campofrio',        buyPrice:1.90,  sellPrice:3.20,  stock:45,  minStock:15, unit:'pièce',
        expiryDate: now.add(const Duration(days: 3))),
    Product(id:'p12',name:'Savon Dove 90g',        barcode:'8720181078828', categoryId:'hygiene', supplier:'Unilever',         buyPrice:0.90,  sellPrice:1.80,  stock:60,  minStock:20, unit:'pièce'),
  ];
}

List<SaleRecord> buildSampleSales() {
  final now = DateTime.now();
  return [
    SaleRecord(id:'s1',  productId:'p1', productName:'Coca-Cola 33cl x24',   quantity:3,  unitPrice:18.90, total:56.70, type:SaleType.sale,    date:now.subtract(const Duration(hours:1))),
    SaleRecord(id:'s2',  productId:'p6', productName:'Café Senseo x36',      quantity:5,  unitPrice:6.90,  total:34.50, type:SaleType.sale,    date:now.subtract(const Duration(hours:2))),
    SaleRecord(id:'s3',  productId:'p3', productName:'Doliprane 1000mg x8',  quantity:10, unitPrice:3.30,  total:0,     type:SaleType.restock, date:now.subtract(const Duration(hours:3)),  note:'Réapprovisionnement urgent'),
    SaleRecord(id:'s4',  productId:'p9', productName:'Lessive Ariel 3kg',    quantity:2,  unitPrice:13.50, total:27.00, type:SaleType.sale,    date:now.subtract(const Duration(hours:5))),
    SaleRecord(id:'s5',  productId:'p5', productName:'T-Shirt Homme M',      quantity:1,  unitPrice:14.90, total:14.90, type:SaleType.return_, date:now.subtract(const Duration(hours:8)),  note:'Mauvaise taille'),
    SaleRecord(id:'s6',  productId:'p12',productName:'Savon Dove 90g',       quantity:8,  unitPrice:1.80,  total:14.40, type:SaleType.sale,    date:now.subtract(const Duration(days:1))),
    SaleRecord(id:'s7',  productId:'p7', productName:'Beurre Président 250g',quantity:12, unitPrice:2.40,  total:28.80, type:SaleType.sale,    date:now.subtract(const Duration(days:1))),
    SaleRecord(id:'s8',  productId:'p4', productName:'Gel Hydroalcoolique',  quantity:4,  unitPrice:3.50,  total:14.00, type:SaleType.sale,    date:now.subtract(const Duration(days:2))),
    SaleRecord(id:'s9',  productId:'p8', productName:'Amoxicilline 500mg',   quantity:3,  unitPrice:6.80,  total:20.40, type:SaleType.sale,    date:now.subtract(const Duration(days:2))),
    SaleRecord(id:'s10', productId:'p6', productName:'Café Senseo x36',      quantity:48, unitPrice:4.50,  total:0,     type:SaleType.restock, date:now.subtract(const Duration(days:3))),
    SaleRecord(id:'s11', productId:'p1', productName:'Coca-Cola 33cl x24',   quantity:2,  unitPrice:18.90, total:37.80, type:SaleType.sale,    date:now.subtract(const Duration(days:3))),
    SaleRecord(id:'s12', productId:'p11',productName:'Jambon Serrano 100g',  quantity:20, unitPrice:3.20,  total:64.00, type:SaleType.sale,    date:now.subtract(const Duration(days:4))),
    SaleRecord(id:'s13', productId:'p10',productName:'iPhone 15 Case',       quantity:1,  unitPrice:24.90, total:24.90, type:SaleType.sale,    date:now.subtract(const Duration(days:5))),
    SaleRecord(id:'s14', productId:'p5', productName:'T-Shirt Homme M',      quantity:5,  unitPrice:14.90, total:74.50, type:SaleType.sale,    date:now.subtract(const Duration(days:6))),
  ];
}
