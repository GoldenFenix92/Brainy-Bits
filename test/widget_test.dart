import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brainybits/main.dart';

void main() {
  testWidgets('App start smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: BrainyBitsApp()));

    // Verify that our app shows the splash screen text.
    expect(find.text('BrainyBits'), findsOneWidget);
  });
}
