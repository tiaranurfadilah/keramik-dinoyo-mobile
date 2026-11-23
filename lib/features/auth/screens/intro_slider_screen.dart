import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/features/auth/screens/splash_screen.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';

class IntroSliderScreen extends StatefulWidget {
  const IntroSliderScreen({super.key});

  @override
  State<IntroSliderScreen> createState() => _IntroSliderScreenState();
}

class _IntroSliderScreenState extends State<IntroSliderScreen> {
  static const _slides = <_SlideData>[
    _SlideData(
      image: 'assets/images/home.png',
      eyebrow: 'Warisan budaya Malang',
      title: 'Dari Tanah Menjadi Cerita',
      description: 'Kenali karya, pengrajin, dan pengalaman keramik.',
    ),
    _SlideData(
      image: 'assets/images/produk1.png',
      eyebrow: 'Karya lokal Dinoyo',
      title: 'Temukan Keramik Pilihan',
      description: 'Jelajahi koleksi keramik yang tersedia di Dinoyo.',
    ),
    _SlideData(
      image: 'assets/images/home2.png',
      eyebrow: 'Kegiatan Dinoyo',
      title: 'Jelajahi Workshop',
      description: 'Lihat jadwal dan informasi workshop yang tersedia.',
    ),
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _openApp();
    }
  }

  void _openApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SplashScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const LogoMark(size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kampung Keramik Dinoyo',
                      style: AppText.sans(size: 16, weight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: _openApp,
                    child: Text(
                      'Lewati',
                      style: AppText.sans(
                        size: 13,
                        weight: FontWeight.w700,
                        color: AppColors.brown,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) => Center(
                    child: SizedBox(
                      height: 270,
                      child: _HeroSlide(
                        data: _slides[index],
                        onExplore: _next,
                        isLast: index == _slides.length - 1,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: index == _page ? 22 : 8,
                          height: 8,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: index == _page
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton.filled(
                    onPressed: _next,
                    tooltip: _page == _slides.length - 1 ? 'Mulai' : 'Lanjut',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSlide extends StatelessWidget {
  const _HeroSlide({
    required this.data,
    required this.onExplore,
    required this.isLast,
  });

  final _SlideData data;
  final VoidCallback onExplore;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              data.image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: AppColors.surface),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x22000000), Color(0xC9000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.eyebrow,
                    style: AppText.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: AppColors.peach,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.title,
                    style: AppText.serif(
                      size: 28,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data.description,
                    style: AppText.sans(
                      size: 14,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: isLast ? 'Mulai Jelajah' : 'Lanjut',
                    showArrow: true,
                    expand: false,
                    height: 44,
                    fontSize: 14,
                    onPressed: onExplore,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String image;
  final String eyebrow;
  final String title;
  final String description;
}
