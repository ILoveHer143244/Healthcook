import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/main.dart';

/// Runs the test on a phone-sized screen (412 x 915) instead of the default 800 x 600.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1236, 2745);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App starts on the login screen', (WidgetTester tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const HealthCookApp());
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('Create account goes through both sign-up steps and onboarding', (WidgetTester tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const HealthCookApp());

    await tapText(tester, 'Create account');
    expect(find.text('Start your wellness journey today'), findsOneWidget);

    await tapText(tester, 'Continue');
    expect(find.text('Your Health Data'), findsOneWidget);

    await tapText(tester, 'Continue');
    expect(find.text('Health Conditions'), findsOneWidget);

    await tapText(tester, 'Diabetes');

    // ">" shows page 2 of the conditions and stays on the same screen.
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Health Conditions'), findsOneWidget);
    expect(find.text('Gout'), findsOneWidget);
    expect(find.text('Diabetes'), findsNothing);

    await tapText(tester, 'Continue');
    expect(find.text('Allergies'), findsOneWidget);
    await tapText(tester, 'Peanuts');

    await tapText(tester, 'Continue');
    expect(find.text('Diet Preference'), findsOneWidget);

    await tapText(tester, 'Back');
    expect(find.text('Allergies'), findsOneWidget);

    await tapText(tester, 'Back');
    expect(find.text('Health Conditions'), findsOneWidget);

    // Skip also moves on: Health Conditions -> Allergies -> Diet Preference.
    await tapText(tester, 'Skip');
    await tapText(tester, 'Skip');
    expect(find.text('Diet Preference'), findsOneWidget);
  });
}
