import 'package:flutter_test/flutter_test.dart';
import 'package:sandbox_engineering/main.dart';

void main() {
  testWidgets('sandbox starts and shows the new material palette', (tester) async {
    await tester.pumpWidget(const SandboxApp());
    expect(find.text('SANDBOX: ENGINEERING'), findsOneWidget);
    expect(find.text('Песок'), findsOneWidget);
    expect(find.text('Вода'), findsOneWidget);
    expect(find.text('Паровая турбина'), findsOneWidget);
  });
}
