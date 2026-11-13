import 'package:flutter/material.dart';
import 'core/routes.dart';
import 'core/theme.dart';

void main() => runApp(const HealthCookApp());

class HealthCookApp extends StatelessWidget {
  const HealthCookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealthCook',
      theme: appTheme,
      initialRoute: Routes.login,
      routes: Routes.table,
    );
  }
}
