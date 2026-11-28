import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthcook/core/routes.dart';
import 'package:healthcook/core/theme.dart';
import 'package:healthcook/main.dart';
import 'package:healthcook/services/appearance.dart';
import 'package:healthcook/services/demo_api.dart';
import 'package:healthcook/services/healthcook_api.dart';
import 'package:healthcook/services/meal_plan_store.dart';
import 'package:healthcook/services/session.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The color of the big "Home" title (kTextDark: near-black, or near-white in dark mode).
Color? homeTitleColor(WidgetTester tester) =>
    tester.widget<Text>(find.text('Home', skipOffstage: false).first).style?.color;

void main() {
  testWidgets('Profile > Dark Mode switches every screen to dark and is saved', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1236, 2745); // phone size
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(() => Appearance.instance.setDark(false)); // the next tests start light

    final api = DemoApi();
    HealthCookApi.instance = api;
    MealPlanStore.instance.clear();
    Session.instance.signIn(await api.login('cris@email.com', 'secret123'));

    // The real app (main.dart), logged in: Home first, then Profile.
    await tester.pumpWidget(const HealthCookApp());
    tester.state<NavigatorState>(find.byType(Navigator).first).pushReplacementNamed(Routes.shell);
    await tester.pumpAndSettle();
    expect(homeTitleColor(tester), kTextDark);

    await tester.tap(find.descendant(of: find.byType(BottomNavigationBar), matching: find.text('Profile')));
    await tester.pumpAndSettle();
    final darkSwitch = find.widgetWithText(SwitchListTile, 'Dark Mode');
    await tester.ensureVisible(darkSwitch);
    expect(tester.widget<SwitchListTile>(darkSwitch).value, isFalse);

    // On: dark theme, dark bottom bar, and the Home tab behind it is redrawn too.
    await tester.tap(darkSwitch);
    await tester.pumpAndSettle();
    expect(Appearance.instance.isDark, isTrue);
    expect(Theme.of(tester.element(darkSwitch)).brightness, Brightness.dark);
    expect(tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).backgroundColor, DarkColors.surface);
    expect(homeTitleColor(tester), DarkColors.textDark);
    expect((await SharedPreferences.getInstance()).getBool('dark_mode'), isTrue);

    // Off again: back to the Figma colors.
    await tester.tap(darkSwitch);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(darkSwitch)).brightness, Brightness.light);
    expect(tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar)).backgroundColor, Colors.white);
    expect(homeTitleColor(tester), kTextDark);
    expect((await SharedPreferences.getInstance()).getBool('dark_mode'), isFalse);
  });

  test('the saved choice is read when the app starts', () async {
    SharedPreferences.setMockInitialValues({'dark_mode': true});
    await Appearance.instance.load();
    expect(Appearance.instance.isDark, isTrue);
    SharedPreferences.setMockInitialValues({});
    await Appearance.instance.load();
    expect(Appearance.instance.isDark, isFalse);
  });
}
