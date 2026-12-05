import 'package:flutter/material.dart';
import 'providers/trade_provider.dart';
import 'screens/dashboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/trade_log_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = TradeProvider();
  await provider.initialize();
  runApp(ForexTradeJournalApp(provider: provider));
}

class ForexTradeJournalApp extends StatelessWidget {
  final TradeProvider provider;

  const ForexTradeJournalApp({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        return MaterialApp(
          title: 'DIZZZY Forex Trade Journal',
          debugShowCheckedModeBanner: false,
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF0F766E),
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF14B8A6),
            brightness: Brightness.dark,
          ),
          home: MainShell(provider: provider),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final TradeProvider provider;

  const MainShell({super.key, required this.provider});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(provider: widget.provider),
      TradeLogScreen(provider: widget.provider),
      SettingsScreen(provider: widget.provider),
    ];

    const titles = [
      'DIZZZY Trade Dashboard',
      'Trade History',
      'Sync & Settings',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          if (widget.provider.isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Sync Trades',
              onPressed: widget.provider.syncTrades,
            ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            selectedIcon: Icon(Icons.candlestick_chart),
            label: 'Trades',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Sync',
          ),
        ],
      ),
    );
  }
}