import 'package:flutter/material.dart';
import 'navigation/main_shell.dart';
import 'theme/app_theme.dart';

void main() => runApp(const WarrantyVaultApp());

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
