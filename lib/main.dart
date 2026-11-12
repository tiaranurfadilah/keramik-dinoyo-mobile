import 'package:flutter/material.dart';

import 'app/app_dependencies.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(KeramikDinoyoApp(dependencies: AppDependencies.create()));

class KeramikDinoyoApp extends StatelessWidget {
  final AppDependencies dependencies;

  const KeramikDinoyoApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kampung Keramik Dinoyo',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: SplashScreen(dependencies: dependencies),
    );
  }
}
