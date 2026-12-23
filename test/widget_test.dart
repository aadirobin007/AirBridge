import 'package:flutter_test/flutter_test.dart';
import 'package:airbridge/main.dart';

void main() {
  testWidgets('AirBridge dashboard launches', (WidgetTester tester) async {
    await tester.pumpWidget(const AirBridgeApp());

    expect(find.text('Share without limits.'), findsOneWidget);
  });
}