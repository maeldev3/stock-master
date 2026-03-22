// lib/screens/scanner_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/app_state.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'products_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({Key? key}) : super(key: key);
  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _lineCtrl;
  late Animation<double> _lineAnim;
  final _manualCtrl = TextEditingController();
  bool _isScanning = false;
  String? _scannedCode;

  @override
  void initState() {
    super.initState();
    _lineCtrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 2))..repeat(reverse: true);
    _lineAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _lineCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _lineCtrl.dispose(); _manualCtrl.dispose(); super.dispose(); }

  void _handleCode(BuildContext ctx, String code) {
    setState(() { _scannedCode = code; _isScanning = false; });
    final state = ctx.read<AppState>();
    final product = state.findByBarcode(code);
    if (product != null) {
      _showFoundProduct(ctx, product);
    } else {
      _showNotFound(ctx, code);
    }
  }

  void _showFoundProduct(BuildContext ctx, Product p) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductFoundSheet(product: p),
    );
  }

  void _showNotFound(BuildContext ctx, String code) {
    showModalBottomSheet(
      context: ctx, backgroundColor: Colors.transparent,
      builder: (_) => _NotFoundSheet(
        barcode: code,
        onCreate: () {
          Navigator.pop(ctx);
          Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AddEditProductScreen(
              product: Product(
                id: '', name: '', barcode: code, categoryId: 'other',
                supplier: '', buyPrice: 0, sellPrice: 0,
                stock: 0, minStock: 5,
              ),
            ),
          ));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        // Camera placeholder (scanline animation)
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0A1628), Color(0xFF0D2137), Color(0xFF0A1628)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
          ),
        ),

        SafeArea(child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(children: [
              GestureDetector(
                onTap: () => context.read<AppState>().setNav(0),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: const Icon(Icons.arrow_back_ios_rounded, size: 16, color: Colors.white),
                ),
              ),
              const Spacer(),
              const Text('Scanner', style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              const Spacer(),
              Container(width: 40),
            ]),
          ),

          const SizedBox(height: 40),

          // Scanner viewfinder
          Center(child: SizedBox(
            width: 260, height: 260,
            child: Stack(children: [
              // Dimmed overlay with hole
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: T.accent.withOpacity(0.5), width: 2),
                ),
              ),
              // Corner brackets
              ..._corners(),
              // Scan line
              AnimatedBuilder(
                animation: _lineAnim,
                builder: (_, __) => Positioned(
                  top: 20 + (_lineAnim.value * 200),
                  left: 20, right: 20,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.transparent,
                        T.accent,
                        T.accent,
                        Colors.transparent,
                      ]),
                      boxShadow: [BoxShadow(
                          color: T.accent.withOpacity(0.5), blurRadius: 8)],
                    ),
                  ),
                ),
              ),
              // Center icon
              if (_scannedCode == null)
                const Center(child: Icon(Icons.qr_code_scanner_rounded,
                    color: Colors.white24, size: 60)),
            ]),
          )),

          const SizedBox(height: 20),
          Text(
            _scannedCode != null
                ? 'Code: $_scannedCode'
                : 'Placez le code-barres dans le cadre',
            style: TextStyle(
              color: _scannedCode != null ? T.accent : Colors.white60,
              fontSize: 13, fontWeight: FontWeight.w500),
          ),

          const SizedBox(height: 32),

          // Manual input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const Row(children: [
                Expanded(child: Divider(color: Colors.white12)),
                Padding(padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('ou saisie manuelle',
                      style: TextStyle(color: Colors.white38, fontSize: 12))),
                Expanded(child: Divider(color: Colors.white12)),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                  child: TextField(
                    controller: _manualCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 14,
                        fontFamily: 'monospace', letterSpacing: 1),
                    decoration: const InputDecoration(
                      hintText: 'Code-barres...',
                      hintStyle: TextStyle(color: Colors.white38, fontSize: 13),
                      border: InputBorder.none, isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                )),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    if (_manualCtrl.text.isNotEmpty) {
                      _handleCode(context, _manualCtrl.text.trim());
                    }
                  },
                  child: Container(
                    height: 48, width: 48,
                    decoration: BoxDecoration(
                      gradient: T.primaryGrad, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.search_rounded, color: Colors.white),
                  ),
                ),
              ]),

              const SizedBox(height: 24),

              // Test buttons
              const Text('Tester avec des codes exemples :',
                  style: TextStyle(color: Colors.white38, fontSize: 11)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _TestChip('Coca-Cola', '5449000000996', () =>
                    _handleCode(context, '5449000000996')),
                _TestChip('Doliprane', '3400936018303', () =>
                    _handleCode(context, '3400936018303')),
                _TestChip('Beurre', '3057640170051', () =>
                    _handleCode(context, '3057640170051')),
                _TestChip('Inconnu', '9999999999999', () =>
                    _handleCode(context, '9999999999999')),
              ]),
            ]),
          ),
        ])),
      ]),
    );
  }

  List<Widget> _corners() {
    const size = 24.0; const thick = 3.0;
    final color = T.accent;
    return [
      Positioned(top:0,left:0,  child: _Corner(size, thick, color, true, true)),
      Positioned(top:0,right:0, child: _Corner(size, thick, color, true, false)),
      Positioned(bottom:0,left:0, child: _Corner(size, thick, color, false, true)),
      Positioned(bottom:0,right:0, child: _Corner(size, thick, color, false, false)),
    ];
  }
}

class _Corner extends StatelessWidget {
  final double size, thick;
  final Color color;
  final bool top, left;
  const _Corner(this.size, this.thick, this.color, this.top, this.left, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size,
    child: CustomPaint(painter: _CornerPainter(color, thick, top, left)));
}

class _CornerPainter extends CustomPainter {
  final Color color; final double thick; final bool top, left;
  _CornerPainter(this.color, this.thick, this.top, this.left);

  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = color..strokeWidth = thick..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    if (top && left)   { c.drawLine(Offset(0,s.height), Offset(0,0), p); c.drawLine(Offset(0,0), Offset(s.width,0), p); }
    if (top && !left)  { c.drawLine(Offset(0,0), Offset(s.width,0), p); c.drawLine(Offset(s.width,0), Offset(s.width,s.height), p); }
    if (!top && left)  { c.drawLine(Offset(0,0), Offset(0,s.height), p); c.drawLine(Offset(0,s.height), Offset(s.width,s.height), p); }
    if (!top && !left) { c.drawLine(Offset(s.width,0), Offset(s.width,s.height), p); c.drawLine(Offset(s.width,s.height), Offset(0,s.height), p); }
  }

  @override bool shouldRepaint(_) => false;
}

class _TestChip extends StatelessWidget {
  final String label, code; final VoidCallback onTap;
  const _TestChip(this.label, this.code, this.onTap, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Text(label, style: const TextStyle(
          color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500)),
    ),
  );
}

// ── Bottom sheets ──────────────────────────────────────────────
class _ProductFoundSheet extends StatelessWidget {
  final Product product;
  const _ProductFoundSheet({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: T.bgCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
          decoration: BoxDecoration(color: T.divider, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: product.category.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(product.category.emoji,
                style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name, style: const TextStyle(
              color: T.ink, fontWeight: FontWeight.w800, fontSize: 16)),
            Text(product.supplier, style: const TextStyle(color: T.ink3, fontSize: 12)),
          ])),
          AlertBadge(level: product.alertLevel),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _Sheet2Tile('Stock', '${product.stock} ${product.unit}', T.primary)),
          const SizedBox(width: 10),
          Expanded(child: _Sheet2Tile('Prix vente', '${product.sellPrice.toStringAsFixed(2)}€', T.blue)),
          const SizedBox(width: 10),
          Expanded(child: _Sheet2Tile('Marge', '${product.margin.toStringAsFixed(0)}%', T.orange)),
        ]),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product)));
          },
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              gradient: T.primaryGrad, borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: T.primary.withOpacity(0.3),
                  blurRadius: 12, offset: const Offset(0,4))],
            ),
            child: const Center(child: Text('Voir le produit',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
          ),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class _Sheet2Tile extends StatelessWidget {
  final String label, value; final Color color;
  const _Sheet2Tile(this.label, this.value, this.color, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: color.withOpacity(0.06), borderRadius: BorderRadius.circular(10),
      border: Border.all(color: color.withOpacity(0.15)),
    ),
    child: Column(children: [
      Text(value, style: TextStyle(
          color: color, fontWeight: FontWeight.w800, fontSize: 15)),
      Text(label, style: const TextStyle(color: T.ink3, fontSize: 10)),
    ]),
  );
}

class _NotFoundSheet extends StatelessWidget {
  final String barcode; final VoidCallback onCreate;
  const _NotFoundSheet({Key? key, required this.barcode, required this.onCreate}) : super(key: key);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: const BoxDecoration(
      color: T.bgCard,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 40, height: 4,
        decoration: BoxDecoration(color: T.divider, borderRadius: BorderRadius.circular(2))),
      const SizedBox(height: 20),
      Container(
        width: 60, height: 60,
        decoration: BoxDecoration(color: T.orangeLt, shape: BoxShape.circle),
        child: const Icon(Icons.search_off_rounded, color: T.orange, size: 30),
      ),
      const SizedBox(height: 14),
      const Text('Produit non trouvé', style: TextStyle(
          color: T.ink, fontWeight: FontWeight.w800, fontSize: 18)),
      const SizedBox(height: 6),
      Text('Code: $barcode', style: const TextStyle(
          color: T.ink3, fontSize: 12, fontFamily: 'monospace', letterSpacing: 1)),
      const SizedBox(height: 24),
      GestureDetector(
        onTap: onCreate,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            gradient: T.primaryGrad, borderRadius: BorderRadius.circular(14)),
          child: const Center(child: Text('Créer ce produit',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))),
        ),
      ),
      const SizedBox(height: 10),
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            color: T.bgSurface, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: T.divider),
          ),
          child: const Center(child: Text('Fermer',
            style: TextStyle(color: T.ink2, fontWeight: FontWeight.w600))),
        ),
      ),
      const SizedBox(height: 8),
    ]),
  );
}
