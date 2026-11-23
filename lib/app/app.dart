import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/services/auth_service.dart';
import 'package:keramik_dinoyo_mobile/features/auth/screens/intro_slider_screen.dart';
import 'package:keramik_dinoyo_mobile/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/viewmodels/review_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class KeramikDinoyoApp extends StatelessWidget {
  const KeramikDinoyoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: ApiClient.instance),
        Provider<TokenStorage>.value(value: TokenStorage.instance),
        Provider<AuthService>.value(value: AuthService.instance),
        Provider<AuthRepository>(
          create: (ctx) => AuthRepository(service: ctx.read<AuthService>()),
        ),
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
        home: const IntroSliderScreen(),
      ),
    );
  }
}
