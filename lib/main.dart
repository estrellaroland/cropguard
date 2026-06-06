// lib/main.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cropguard/screens/home_screen.dart';
import 'package:cropguard/screens/monitor_screen.dart';
import 'package:cropguard/screens/alerts_screen.dart';
import 'package:cropguard/screens/about_screen.dart';
import 'package:cropguard/services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(const CropGuardApp());
}

class CropGuardApp extends StatelessWidget {
  const CropGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CropGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1A0D),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF43A047),
          secondary: Color(0xFF66BB6A),
          surface: Color(0xFF122912),
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  MAIN SHELL — Bottom navigation
// ════════════════════════════════════════════════════════════
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.bar_chart_rounded, label: 'Monitor'),
    _NavItem(icon: Icons.notifications_rounded, label: 'Alerts'),
    _NavItem(icon: Icons.info_rounded, label: 'About'),
  ];

  final List<String> _titles = const [
    'CropGuard',
    'UV Monitor',
    'Alerts',
    'About',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1A0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1A0D),
        elevation: 0,
        title: Row(
          children: [
            const Text('🌱', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              _titles[_index],
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          // Live indicator dot
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF43A047),
                  ),
                ),
                const SizedBox(width: 5),
                Text('Live',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: const Color(0xFF43A047))),
              ],
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          MonitorScreen(),
          AlertsScreen(),
          AboutScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F1E0F),
          border: Border(top: BorderSide(color: Color(0xFF1E3320), width: 0.5)),
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFF1B5E20),
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: _navItems
              .map((item) => NavigationDestination(
                    icon: Icon(item.icon, color: Colors.white38),
                    selectedIcon:
                        Icon(item.icon, color: const Color(0xFF66BB6A)),
                    label: item.label,
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
