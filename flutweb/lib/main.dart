import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'widgets/liquid_glass_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Client API',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: GlassTheme.bgDark,
        colorScheme: const ColorScheme.dark(
          primary: GlassTheme.burgundyAccent,
          secondary: GlassTheme.burgundySoft,
          surface: GlassTheme.bgGreyMid,
          onSurface: Colors.white,
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}