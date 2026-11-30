import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'services/appearance.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Appearance.instance.load(); // dark mode on or off, saved on the phone
  runApp(const HealthCookApp());
}

class HealthCookApp extends StatelessWidget {
  const HealthCookApp({super.key});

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
          // The website opens on the landing page, the phone app on Login.
          initialRoute: kIsWeb ? Routes.landing : Routes.login,
          routes: Routes.table,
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
