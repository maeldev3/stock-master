// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'theme/app_theme.dart';
import 'services/app_state.dart';
import 'screens/dashboard_screen.dart';
import 'screens/products_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(ChangeNotifierProvider(
    create: (_) => AppState()..init(),
    child: const StockMasterApp(),
  ));
}

class StockMasterApp extends StatelessWidget {
  const StockMasterApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StockMaster',
    debugShowCheckedModeBanner: false,
    theme: T.theme,
    home: const MainShell(),
  );
}

class MainShell extends StatelessWidget {
  const MainShell({Key? key}) : super(key: key);

  static const _screens = [
    DashboardScreen(),
    ProductsScreen(),
    ScannerScreen(),
    AlertsScreen(),
    SalesScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final idx   = state.navIndex;

    return Scaffold(
      backgroundColor: T.bg,
      body: IndexedStack(index: idx, children: _screens),
      extendBody: true,
      bottomNavigationBar: _BottomNav(selectedIndex: idx,
          onTap: (i) => state.setNav(i),
          alertCount: state.alertCount),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selectedIndex, alertCount;
  final ValueChanged<int> onTap;
  const _BottomNav({Key? key, required this.selectedIndex,
      required this.onTap, required this.alertCount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(Icons.dashboard_rounded,      'Dashboard', null),
      _NavItem(Icons.inventory_2_rounded,    'Produits',  null),
      _NavItem(Icons.qr_code_scanner_rounded,'Scanner',   null),
      _NavItem(Icons.warning_amber_rounded,  'Alertes',   alertCount > 0 ? alertCount : null),
      _NavItem(Icons.receipt_long_rounded,   'Historique',null),
      _NavItem(Icons.settings_rounded,       'Réglages',  null),
    ];

    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16,
          MediaQuery.of(context).padding.bottom + 10),
      height: 64,
      decoration: BoxDecoration(
        color: T.ink,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x40000000),
            blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((e) {
          final i   = e.key;
          final item = e.value;
          final sel = selectedIndex == i;

          // Scanner gets special treatment
          if (i == 2) return GestureDetector(
            onTap: () => onTap(i),
            child: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                gradient: sel ? T.primaryGrad : const LinearGradient(
                    colors: [Color(0xFF1E2D20), Color(0xFF1A2B1E)]),
                shape: BoxShape.circle,
                boxShadow: sel ? [BoxShadow(color: T.primary.withOpacity(0.4),
                    blurRadius: 12, offset: const Offset(0,3))] : [],
              ),
              child: Icon(item.icon, color: sel ? Colors.white : Colors.white54, size: 22),
            ),
          );

          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Stack(clipBehavior: Clip.none, children: [
                Column(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: sel ? T.primary.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.icon,
                      size: 20,
                      color: sel ? T.accent : Colors.white38),
                  ),
                  const SizedBox(height: 1),
                  Text(item.label, style: TextStyle(
                    color: sel ? T.accent : Colors.white30,
                    fontSize: 9,
                    fontWeight: sel ? FontWeight.w700 : FontWeight.w400)),
                ]),
                if (item.badge != null) Positioned(
                  top: 4, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: T.orange, shape: BoxShape.circle),
                    child: Text('${item.badge}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon; final String label; final int? badge;
  const _NavItem(this.icon, this.label, this.badge);
}
