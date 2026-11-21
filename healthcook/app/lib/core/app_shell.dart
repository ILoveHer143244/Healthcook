import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'routes.dart';
import 'theme.dart';

/// Tab numbers of the bottom navigation.
abstract final class AppTab {
  static const home = 0;
  static const recipes = 1;
  static const scan = 2;
  static const mealPlan = 3;
  static const wellness = 4;
  static const profile = 5;
}

/// Bottom navigation: Home, Recipe, Food Scan, Meal Plan, Wellness, Profile.
///
/// Each tab has its own page stack, so detail pages (Recipe detail, Ingredient information, ...)
/// open ABOVE the tab and the bottom bar stays visible, like in the Figma screens.
/// Inside a tab, open pages as usual: Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe).
/// To switch tabs from a page: AppShell.goToTab(context, AppTab.recipes).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static void goToTab(BuildContext context, int tab) =>
      context.findAncestorStateOfType<_AppShellState>()?._select(tab);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = AppTab.home;

  static const _tabs = [
    (Routes.home, 'Home', Icons.home_outlined),
    (Routes.recipeLibrary, 'Recipe', Icons.search),
    (Routes.scan, 'Food Scan', Icons.camera_alt_outlined),
    (Routes.mealPlanner, 'Meal Plan', Icons.calendar_month_outlined),
    (Routes.wellnessGuide, 'Wellness', Icons.favorite_border),
    (Routes.profile, 'Profile', Icons.person_outline),
  ];

  final _navigatorKeys = List.generate(_tabs.length, (_) => GlobalKey<NavigatorState>());

  void _select(int tab) {
    if (tab == _index) {
      // Tapping the open tab again goes back to its first page.
      _navigatorKeys[tab].currentState?.popUntil((route) => route.isFirst);
    } else {
      setState(() => _index = tab);
    }
  }

  Route<dynamic> _buildRoute(RouteSettings settings) {
    final builder = Routes.table[settings.name] ?? (_) => Center(child: Text('No page named ${settings.name}'));
    return MaterialPageRoute(builder: builder, settings: settings);
  }

  /// Phone back button: close the open detail page first, then go to Home, then leave the app.
  void _handleBack() {
    final navigator = _navigatorKeys[_index].currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.pop();
    } else if (_index != AppTab.home) {
      setState(() => _index = AppTab.home);
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (int i = 0; i < _tabs.length; i++)
              Navigator(
                key: _navigatorKeys[i],
                onGenerateInitialRoutes: (navigator, initialRoute) => [_buildRoute(RouteSettings(name: _tabs[i].$1))],
                onGenerateRoute: _buildRoute,
              ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: kStepDone, width: 1.5))),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            elevation: 0,
            currentIndex: _index,
            onTap: _select,
            selectedItemColor: kGreenText,
            unselectedItemColor: kTextDark,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: [
              for (final t in _tabs) BottomNavigationBarItem(icon: Icon(t.$3, size: 26), label: t.$2),
            ],
          ),
        ),
      ),
    );
  }
}
