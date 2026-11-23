import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'login_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _openLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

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
                  const Spacer(flex: 3),
                  Container(
                    width: 192,
                    height: 192,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 0,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const LogoMark(size: 124),
                  ),
                  const SizedBox(height: 82),
                  Text(
                    'KAMPUNG KERAMIK',
                    textAlign: TextAlign.center,
                    style: AppText.sans(
                      size: 34,
                      weight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'DINOYO',
                    textAlign: TextAlign.center,
                    style: AppText.sans(
                      size: 34,
                      weight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 62,
                    height: 1,
                    color: AppColors.ink,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '“Dari tanah menjadi cerita”',
                    textAlign: TextAlign.center,
                    style: AppText.serif(
                      size: 16,
                      weight: FontWeight.w600,
                      style: FontStyle.italic,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Eksplorasi Keramik\nTemukan berbagai karya keramik dari pengrajin lokal Dinoyo.',
                    textAlign: TextAlign.center,
                    style: AppText.sans(
                      size: 14,
                      color: AppColors.brown,
                      height: 1.25,
                    ),
                  ),
                  const Spacer(flex: 6),
                  PrimaryButton(
                    label: 'Mulai Eksplorasi',
                    height: 48,
                    fontSize: 14,
                    expand: false,
                    onPressed: () => _openLogin(context),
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
