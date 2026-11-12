import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/workshop_repository.dart';
import 'screens/auth/splash_screen.dart';
import 'theme/app_theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/review_viewmodel.dart';

void main() => runApp(const KeramikDinoyoApp());

class KeramikDinoyoApp extends StatelessWidget {
  const KeramikDinoyoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repository: sumber data
        Provider<AuthRepository>(create: (_) => AuthRepository()),
        Provider<CatalogRepository>.value(value: CatalogRepository.instance),
        ChangeNotifierProvider<WorkshopRepository>.value(
          value: WorkshopRepository.instance,
        ),

        // ViewModel yang dipakai banyak layar
        ChangeNotifierProvider<AuthViewModel>(
          create: (ctx) => AuthViewModel(ctx.read<AuthRepository>()),
        ),
        ChangeNotifierProvider<ReviewViewModel>(
          create: (ctx) => ReviewViewModel(ctx.read<WorkshopRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Kampung Keramik Dinoyo',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
