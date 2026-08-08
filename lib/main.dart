import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/dfx_theme.dart';
import 'screens/auth/splash_screen.dart';

void main() {
  // ProviderScope is the root of the app's state graph (networking, auth,
  // and every future feature provider resolve through it).
  runApp(const ProviderScope(child: DFXApp()));
}

class DFXApp extends StatelessWidget {
  const DFXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DFX Solution',
      debugShowCheckedModeBanner: false,
      theme: DFXTheme.light(),
      home: const SplashScreen(),
    );
  }
}
