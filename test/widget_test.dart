import 'package:flutter_test/flutter_test.dart';
import 'package:sandbox_engineering/main.dart';

void main() {
  testWidgets('workshop screen renders', (tester) async {
    await tester.pumpWidget(const SandboxApp());
    expect(find.text('SANDBOX: ENGINEERING'), findsOneWidget);
    expect(find.text('ПАУЗА'), findsOneWidget);
  });
}
