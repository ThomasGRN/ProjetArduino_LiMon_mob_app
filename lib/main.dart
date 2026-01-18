import 'package:flutter/material.dart';
import 'package:projet_arduino/core/themes/main_theme.dart';
import 'package:projet_arduino/features/splash_screen/presentation/splash_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    debugPrint('MAIN: app starting');

    return MaterialApp(
      title: 'LIMON',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.base(),
      home: SplashPage(),
    );
  }
}
