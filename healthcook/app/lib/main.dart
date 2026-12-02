import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'services/appearance.dart';
import 'services/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Appearance.instance.load(); // dark mode on or off, saved on the phone
  await Session.instance.restore(); // stay logged in
  runApp(const HealthCookApp());
}

class HealthCookApp extends StatelessWidget {
  const HealthCookApp({super.key});

  /// The first page. On the website the browser address decides it ([requested], e.g. after a refresh), so pages
  /// that need a login or data from the page before (the app, cooking mode, the sign-up steps) are replaced by the
  /// app when the user is logged in, and by the landing page / Login when not.
  static String startPage(String requested, {required bool signedIn}) {
    final home = signedIn ? Routes.shell : (kIsWeb ? Routes.landing : Routes.login);
    if (requested.startsWith('/admin') && Routes.table.containsKey(requested)) return requested; // admin panel
    const public = {Routes.landing, Routes.forgotPassword, Routes.termsPrivacy};
    if (public.contains(requested)) return requested;
    if (!signedIn && (requested == Routes.login || requested == Routes.register)) return requested;
    return home;
  }

  @override
  Widget build(BuildContext context) {
    // Profile > Dark Mode switches between the light (Figma) and the dark theme.
    return ListenableBuilder(
      listenable: Appearance.instance,
      builder: (context, _) {
        final dark = Appearance.instance.isDark;
        return MaterialApp(
          title: 'HealthCook',
          theme: dark ? darkAppTheme : appTheme,
          // The website opens on the landing page, the phone app on Login (or the app when still logged in).
          initialRoute: startPage('/', signedIn: Session.instance.user != null),
          onGenerateInitialRoutes: (requested) {
            final name = startPage(requested, signedIn: Session.instance.user != null);
            return [MaterialPageRoute(builder: Routes.table[name]!, settings: RouteSettings(name: name))];
          },
          routes: Routes.table,
          scrollBehavior: const _AppScrollBehavior(),
          // Status bar icons: dark on the light theme, light on the dark one.
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: child!,
          ),
        );
      },
    );
  }
}

/// On the website, the side-scrolling rows (Featured Recipes, ...) can also be dragged with the mouse.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {...super.dragDevices, PointerDeviceKind.mouse};
}
