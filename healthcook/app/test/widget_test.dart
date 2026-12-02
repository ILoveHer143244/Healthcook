import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/api_client.dart';
import 'package:healthcook/main.dart';
import 'package:healthcook/models/user_profile.dart';
import 'package:healthcook/services/demo_api.dart';
import 'package:healthcook/services/healthcook_api.dart';
import 'package:healthcook/services/session.dart';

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
  setUp(() {
    HealthCookApi.instance = DemoApi(); // sample data, no server
    Session.instance.signOut(); // each test starts logged out (a logged-in user opens the app, not Login)
  });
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

    // Step 1 checks the fields first.
    await tapText(tester, 'Continue');
    expect(find.text('Please enter your full name.'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Cris Banquil');
    await tester.enterText(fields.at(1), 'cris@email.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret12');
    await tapText(tester, 'Continue');
    expect(find.text('The passwords do not match.'), findsOneWidget);
    await tester.enterText(fields.at(3), 'secret123');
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

  testWidgets('Back from Health Conditions, then Continue: the account is not created twice', (tester) async {
    usePhoneScreen(tester);
    final api = _OneAccountApi();
    HealthCookApi.instance = api;
    await tester.pumpWidget(const HealthCookApp());

    await tapText(tester, 'Create account');
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Mia Santos');
    await tester.enterText(fields.at(1), 'mia@email.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret123');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Continue');
    expect(find.text('Health Conditions'), findsOneWidget);

    await tapText(tester, 'Back');
    expect(find.text('Your Health Data'), findsOneWidget);
    await tapText(tester, 'Continue');
    expect(find.text('Health Conditions'), findsOneWidget);
    expect(find.textContaining('already exists'), findsNothing);
    expect(api.registered, 1);
  });
}

/// Like the backend: the same email cannot register twice.
class _OneAccountApi extends DemoApi {
  int registered = 0;

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    int? birthYear,
    String? sex,
  }) {
    if (registered++ > 0) throw const ApiException('An account with this email already exists.', statusCode: 409);
    return super.register(fullName: fullName, email: email, password: password, birthYear: birthYear, sex: sex);
  }
}
