import 'package:flutter/material.dart';
import 'data/app_settings.dart';
import 'data/purchase_store.dart';
import 'navigation/main_shell.dart';
import 'theme/app_theme.dart';
import 'widgets/app_button.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const StartupGate(),
    );
  }
}

/// Loads settings and purchases from the database before showing the app.
/// Shows a spinner while loading and a retry screen if loading fails.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  late Future<void> _init = _load();

  Future<void> _load() async {
    await AppSettings.load();
    await PurchaseStore.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppColors.expiredText),
                    const SizedBox(height: AppSpacing.m),
                    const Text('Could not open your data', style: AppText.title),
                    const SizedBox(height: AppSpacing.s),
                    const Text('Close other apps or restart the phone, then try again.',
                        textAlign: TextAlign.center, style: AppText.caption),
                    const SizedBox(height: AppSpacing.l),
                    SizedBox(
                      width: 220,
                      child: AppButton(label: 'Try again', onPressed: () => setState(() => _init = _load())),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const MainShell(); // start screen = Dashboard (Home tab)
      },
    );
  }
}