import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme/jros_colors.dart';
import 'screens/auth/splash_screen.dart';

void main() {
  runApp(const JROSApp());
}

class JROSApp extends StatelessWidget {
  const JROSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JROS Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: JROSColors.cream,
        textTheme: GoogleFonts.montserratTextTheme(Theme.of(context).textTheme),
        primaryColor: JROSColors.gold,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: JROSColors.gold,
          secondary: JROSColors.ink,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
