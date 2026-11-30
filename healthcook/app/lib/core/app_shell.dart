import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/session.dart';
import '../widgets/app_logo.dart';
import 'responsive.dart';
import 'routes.dart';
import 'app_colors.dart';

/// Tab numbers of the bottom navigation.
abstract final class AppTab {
  static const home = 0;
  static const recipes = 1;
  static const scan = 2;
  static const mealPlan = 3;
  static const wellness = 4;
  static const profile = 5;
}

/// Asks "Log out?", then signs out and opens the Login screen (Profile > Log Out, and the web sidebar).
Future<void> confirmLogOut(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('You will need to log in again to use HealthCook.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: kRed),
          child: const Text('Log Out'),
        ),
      ],
    ),
  );
  if (yes == true && context.mounted) {
    Session.instance.signOut();
    // The root navigator, so the bottom bar / sidebar is closed too.
    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(Routes.login, (_) => false);
  }
}

/// Bottom navigation: Home, Recipe, Food Scan, Meal Plan, Wellness, Profile.
/// On a wide window (the website) it is the Figma web sidebar on the left instead, with Log out under it.
///
/// Each tab has its own page stack, so detail pages (Recipe detail, Ingredient information, ...)
/// open ABOVE the tab and the bottom bar stays visible, like in the Figma screens.
/// Inside a tab, open pages as usual: Navigator.pushNamed(context, Routes.recipeDetail, arguments: recipe).
/// To switch tabs from a page: AppShell.goToTab(context, AppTab.recipes).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  static void goToTab(BuildContext context, int tab) => context.findAncestorStateOfType<_AppShellState>()?._select(tab);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = AppTab.home;

  /// Route, bottom bar label, icon, sidebar label (web).
  static const _tabs = [
    (Routes.home, 'Home', Icons.home_outlined, 'Home'),
    (Routes.recipeLibrary, 'Recipe', Icons.search, 'Recipe'),
    (Routes.scan, 'Food Scan', Icons.camera_alt_outlined, 'Food Scanner'),
    (Routes.mealPlanner, 'Meal Plan', Icons.calendar_month_outlined, 'Meal planner'),
    (Routes.wellnessGuide, 'Wellness', Icons.favorite_border, 'Wellness'),
    (Routes.profile, 'Profile', Icons.person_outline, 'Profile'),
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
    final pages = IndexedStack(
      index: _index,
      children: [
        for (int i = 0; i < _tabs.length; i++)
          Navigator(
            key: _navigatorKeys[i],
            onGenerateInitialRoutes: (navigator, initialRoute) => [_buildRoute(RouteSettings(name: _tabs[i].$1))],
            onGenerateRoute: _buildRoute,
          ),
      ],
    );
    final wide = isWide(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Sidebar(
                    items: [for (final t in _tabs) (t.$4, t.$3)],
                    selected: _index,
                    onSelect: _select,
                  ),
                  VerticalDivider(width: 1, color: kFieldBorder),
                  Expanded(child: pages),
                ],
              )
            : pages,
        bottomNavigationBar: wide
            ? null
            : Container(
                decoration: BoxDecoration(border: Border(top: BorderSide(color: kStepDone, width: 1.5))),
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: kSurface,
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

/// Figma web sidebar: logo, the six pages, and Log out (red) under a line.
class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.items, required this.selected, required this.onSelect});

  final List<(String, IconData)> items;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: kSurface,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
                padding: EdgeInsets.fromLTRB(20, 22, 12, 18),
                child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: AppLogo(iconSize: 48))),
            Divider(height: 1, color: kFieldBorder),
            const SizedBox(height: 12),
            for (int i = 0; i < items.length; i++)
              _SidebarItem(label: items[i].$1, icon: items[i].$2, selected: i == selected, onTap: () => onSelect(i)),
            const SizedBox(height: 12),
            Divider(height: 1, color: kFieldBorder),
            const SizedBox(height: 8),
            _SidebarItem(label: 'Log out', icon: Icons.logout, color: kRed, onTap: () => confirmLogOut(context)),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.label, required this.icon, required this.onTap, this.selected = false, this.color});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  final Color? color; // null: kTextDark

  @override
  Widget build(BuildContext context) {
    final c = selected ? kGreenText : (color ?? kTextDark);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: selected ? kMint.withValues(alpha: 0.5) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(children: [
              Icon(icon, size: 22, color: c),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      color: c,
                      fontWeight: selected || color != null ? FontWeight.w600 : FontWeight.w400,
                    )),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
