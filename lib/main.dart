import 'package:flutter/material.dart';
import 'theme/kings_theme.dart';
import 'views/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KingsBuildersApp());
}

class KingsBuildersApp extends StatelessWidget {
  const KingsBuildersApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Kings Builders & Developers",
      debugShowCheckedModeBanner: false,
      theme: KingsTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
