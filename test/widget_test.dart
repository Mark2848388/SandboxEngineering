import 'package:flutter_test/flutter_test.dart';
import 'package:sandbox_engineering/main.dart';

void main() {
  testWidgets('sandbox starts and shows material tools', (tester) async {
    await tester.pumpWidget(const PixelSandboxApp());
    expect(find.text('PIXEL SANDBOX'), findsOneWidget);
    expect(find.text('Песок'), findsOneWidget);
    expect(find.text('Вода'), findsOneWidget);
    expect(find.text('Стереть'), findsOneWidget);
  });
}
