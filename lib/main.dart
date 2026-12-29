import 'package:flutter/material.dart';
import 'data/app_settings.dart';
import 'data/purchase_store.dart';
import 'navigation/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSettings.load();
  await PurchaseStore.load();
  runApp(const WarrantyVaultApp());
}

class WarrantyVaultApp extends StatelessWidget {
  const WarrantyVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WarrantyVault',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainShell(), // start screen = Dashboard (Home tab)
    );
  }
}