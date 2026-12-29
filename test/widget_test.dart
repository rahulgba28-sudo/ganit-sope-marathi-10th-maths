import 'package:flutter_test/flutter_test.dart';
import 'package:ganit_sope/main.dart';

void main() {
  testWidgets('GanitSopeApp boots cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const GanitSopeApp());
    expect(find.byType(GanitSopeApp), findsOneWidget);
  });
}
