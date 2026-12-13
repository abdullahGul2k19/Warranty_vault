import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('app starts on the Dashboard', (tester) async {
    await tester.pumpWidget(const WarrantyVaultApp());
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
