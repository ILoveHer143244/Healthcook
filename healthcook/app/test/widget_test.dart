import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/main.dart';

void main() {
  testWidgets('App starts on the login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const HealthCookApp());
    expect(find.text('Login - build from Figma'), findsOneWidget);
  });
}
