import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'login_screen.dart';
import 'package:keramik_dinoyo_mobile/app/presentation/screens/main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final hasSession = await context.read<AuthRepository>().restoreSession();
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => hasSession ? const MainShell() : const LoginScreen(),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error.message;
      });
    }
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
                    label: _isLoading
                        ? 'Memeriksa sesi...'
                        : _error == null
                            ? 'Memuat...'
                            : 'Coba lagi',
                    height: 50,
                    fontSize: 16,
                    isLoading: _isLoading,
                    onPressed: _isLoading || _error == null ? null : _start,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppText.sans(size: 13, color: AppColors.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
