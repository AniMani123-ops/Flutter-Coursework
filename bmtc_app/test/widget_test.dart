// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:bmtc_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BmtcApp());
    // App renders loading screen
    expect(find.text('BMTC Bus Routes'), findsWidgets);
  });
}
