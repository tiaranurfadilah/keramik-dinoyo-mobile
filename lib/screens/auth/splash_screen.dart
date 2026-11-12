import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Foto keramik sebagai latar
          const AssetPic(
            'assets/images/splash_bg.jpg',
            fallbackColor: Color(0xFFE9DFD5),
            showFallbackIcon: false,
          ),

          // Lapisan krem: lebih terang di bawah supaya tombol terbaca
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromRGBO(242, 238, 232, 0.55),
                  Color.fromRGBO(242, 238, 232, 0.80),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
              child: Column(
                children: [
                  const Spacer(flex: 5),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    alignment: Alignment.center,
                    child: const LogoMark(size: 62),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Kampung Keramik',
                    textAlign: TextAlign.center,
                    style: AppText.sans(
                      size: 26,
                      weight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Dinoyo',
                    textAlign: TextAlign.center,
                    style: AppText.sans(
                      size: 30,
                      weight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Dari tanah menjadi cerita',
                    textAlign: TextAlign.center,
                    style: AppText.serif(
                      size: 16,
                      weight: FontWeight.w600,
                      style: FontStyle.italic,
                      color: AppColors.brown,
                    ),
                  ),
                  const Spacer(flex: 6),
                  PrimaryButton(
                    label: 'Mulai',
                    height: 50,
                    fontSize: 16,
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
