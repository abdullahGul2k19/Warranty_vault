import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/purchase_list_screen.dart';
import '../screens/receipt_vault_screen.dart';
import '../screens/settings_screen.dart';
import 'app_nav.dart';

/// Bottom tab bar: Home, Purchases, Vault, Settings.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _tabs = <Widget>[
    DashboardScreen(),
    PurchaseListScreen(),
    ReceiptVaultScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppNav.tabIndex,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: _tabs),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => AppNav.tabIndex.value = i,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'Purchases'),
            NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Vault'),
            NavigationDestination(
                icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
