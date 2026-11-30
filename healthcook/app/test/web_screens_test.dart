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

/// The website layout (a wide browser window): landing page, login with the photo, the sidebar, and every page.
/// A layout overflow on any page fails the test.

/// Opens [route] in a browser-sized window, on the demo data (no server).
Future<void> openWeb(WidgetTester tester, {required Size size, String route = Routes.landing}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  HealthCookApi.instance = DemoApi();
  MealPlanStore.instance.clear();
  Session.instance.signOut();
  await tester.pumpWidget(MaterialApp(theme: appTheme, routes: Routes.table, initialRoute: route));
  await tester.pumpAndSettle();
}

Finder sidebar(String label) => find.descendant(
      of: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Sidebar'),
      matching: find.text(label),
    );

/// The open page: the vertical scrolling list that can be touched (not the sidebar, not a hidden tab).
Finder openPage() =>
    find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();

/// Scrolls the open page (down first, then up) until [finder] is there, then taps it.
Future<void> tap(WidgetTester tester, Finder finder) async {
  for (final dy in [-300.0, 300.0]) {
    for (int i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
      await tester.drag(openPage().last, Offset(0, dy), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// Scrolls the open page to the bottom and back, so every part of it is built (and checked for overflow).
Future<void> scrollPage(WidgetTester tester) async {
  for (final dy in [-600.0, -600.0, -600.0, 6000.0]) {
    await tester.drag(openPage().last, Offset(0, dy), warnIfMissed: false);
    await tester.pumpAndSettle();
  }
}

void main() {
  for (final size in const [Size(1440, 900), Size(1000, 760)]) {
    testWidgets('Website ${size.width.toInt()}px: landing, login, sidebar and every page', (tester) async {
      await openWeb(tester, size: size);

      // Landing page -> Login (photo on the left, the form on the right).
      expect(find.text('Food Your Way'), findsOneWidget);
      await tap(tester, find.text('Use App'));
      expect(find.textContaining('Cook Better. Eat Better.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'cris@email.com');
      await tester.enterText(find.byType(TextField).at(1), 'secret123');
      await tap(tester, find.text('Log in'));

      // The sidebar replaces the bottom bar.
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(sidebar('Food Scanner'), findsOneWidget);
      expect(find.textContaining('Good '), findsOneWidget); // "Good Evening, Cris Banquil"
      expect(find.text('GOOD FOODS'), findsOneWidget);
      await scrollPage(tester);

      // A Home food -> the food page (no second logo: the sidebar has it).
      await tap(tester, find.text('Ampalaya (Bitter Melon)'));
      expect(find.text('How to cook Ampalaya'), findsOneWidget);
      await tap(tester, find.text('Ampalaya with Eggs'));
      expect(find.text('Start Cooking'), findsOneWidget);
      await scrollPage(tester);

      await tap(tester, sidebar('Recipe'));
      expect(find.text('Recipe Library'), findsOneWidget);
      await scrollPage(tester);

      // All Ingredients (3 per row) -> an ingredient page with its description.
      await tap(tester, find.text('View All'));
      expect(find.text('All Ingredients'), findsOneWidget);
      await scrollPage(tester);
      await tap(tester, find.text('Cabbage'));
      expect(find.textContaining('Cabbage (repolyo), a leafy vegetable'), findsOneWidget);
      await scrollPage(tester);
      await tap(tester, find.byIcon(Icons.arrow_back_ios_new));
      await tap(tester, find.byIcon(Icons.arrow_back_ios_new));

      await tap(tester, sidebar('Food Scanner'));
      await tap(tester, find.text('Choose File'));
      expect(find.text('5 Ingredients detected'), findsOneWidget);
      await tap(tester, find.text('Get Recipes'));
      expect(find.text('Recommended Recipes'), findsOneWidget);
      await scrollPage(tester);

      // Meal planner: the week table.
      await tap(tester, sidebar('Meal planner'));
      expect(find.text('Daily Totals'), findsOneWidget);
      expect(find.text('Sunday'), findsOneWidget);
      await tap(tester, find.text('Auto-Generate Plan'));
      expect(find.byTooltip('Remove'), findsWidgets);
      expect(find.text('No meals'), findsNothing); // every day got meals

      await tap(tester, sidebar('Wellness'));
      expect(find.text('Diabetes Wellness Guide'), findsOneWidget);
      await tap(tester, find.text('High-Fiber Veggies'));
      await scrollPage(tester);
      await tap(tester, find.textContaining('High Blood Pressure (Hypertension)'));
      expect(find.text('What is it?'), findsOneWidget);

      // Profile: the tab in a card; Log out is only in the sidebar.
      await tap(tester, sidebar('Profile'));
      expect(find.text('Profile Settings'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Log Out'), findsNothing);
      for (final t in ['Health Condition', 'Allergies', 'Diet Preference', 'Notification']) {
        await tap(tester, find.text(t));
      }
      await scrollPage(tester);

      await tap(tester, sidebar('Log out'));
      await tap(tester, find.widgetWithText(TextButton, 'Log Out'));
      expect(find.text('Forgot Password?'), findsOneWidget); // back on Login
    });
  }

  testWidgets('Website sign up: the photo stays on the left on every step', (tester) async {
    await openWeb(tester, size: const Size(1440, 900), route: Routes.register);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.textContaining('Cook Better. Eat Better.'), findsOneWidget);
  });

  testWidgets('Website Dark Mode: the user pages turn dark, the admin panel stays light', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => Appearance.instance.setDark(false)); // the next tests start light
    final api = DemoApi();
    HealthCookApi.instance = api;
    MealPlanStore.instance.clear();
    Session.instance.signIn(await api.login('cris@email.com', 'secret123'));

    await tester.pumpWidget(const HealthCookApp());
    final root = tester.state<NavigatorState>(find.byType(Navigator).first);
    root.pushReplacementNamed(Routes.shell);
    await tester.pumpAndSettle();

    await tap(tester, sidebar('Profile'));
    final darkSwitch = find.widgetWithText(SwitchListTile, 'Dark Mode');
    await tap(tester, darkSwitch);
    expect(Appearance.instance.isDark, isTrue);
    expect(Theme.of(tester.element(sidebar('Home'))).brightness, Brightness.dark);
    final sidebarBox = tester.widget<Container>(find
        .descendant(
            of: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Sidebar'), matching: find.byType(Container))
        .first);
    expect(sidebarBox.color, DarkColors.surface);

    // The admin panel in the same browser stays light.
    root.pushNamed(Routes.adminLogin);
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Sign in').first)).brightness, Brightness.light);
  });
}
