import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/viewmodels/kegiatan_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/widgets/workshop_widgets.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart'
    show BackToHomeButton;
import 'detail_workshop_screen.dart';
import 'ulasan_anda_screen.dart';

class KegiatanScreen extends StatelessWidget {
  /// Dipanggil saat tombol kembali ditekan (pindah ke tab Home).
  final VoidCallback? onBack;

  const KegiatanScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<KegiatanViewModel>(
      create: (ctx) => KegiatanViewModel(ctx.read<WorkshopRepository>()),
      child: _KegiatanView(onBack: onBack),
    );
  }
}

class _KegiatanView extends StatelessWidget {
  final VoidCallback? onBack;

  const _KegiatanView({this.onBack});

  // Buka layar lain, lalu segarkan saat kembali.
  Future<void> _open(BuildContext context, Widget page) async {
    final vm = context.read<KegiatanViewModel>();

    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );

    vm.refresh();
  }

  Future<void> _openRoute(BuildContext context) async {
    final ok = await context.read<KegiatanViewModel>().openTourRoute();

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<KegiatanViewModel>();

    return Scaffold(
      backgroundColor: AppColors.workshopBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _Header(onBack: onBack),
            const SizedBox(height: 18),
            const Text(
              'Kegiatan di Dinoyo',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: AppColors.workshopText,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Jadwal workshop yang tersedia dari pengelola.',
              style: TextStyle(
                  fontSize: 16, color: AppColors.workshopMuted, height: 1.5),
            ),
            if (vm.isLoading && vm.workshops.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (vm.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    Text(vm.error!, style: const TextStyle(color: AppColors.error)),
                    TextButton(onPressed: vm.refresh, child: const Text('Coba lagi')),
                  ],
                ),
              ),
            for (final w in vm.workshops)
              _WorkshopCard(
                workshop: w,
                onOpen: () => _open(context, DetailWorkshopScreen(workshop: w)),
              ),
            _TourCard(
              tour: vm.tour,
              onOpenRoute: () => _openRoute(context),
            ),
            const SizedBox(height: 20),
            const _TrustNote(),
            const SizedBox(height: 14),
            SoftButton(
              label: vm.myReviewCount > 0
                  ? 'Ulasan Anda (${vm.myReviewCount})'
                  : 'Ulasan Anda',
              icon: Icons.rate_review_outlined,
              onPressed: () => _open(context, const UlasanAndaScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback? onBack;

  const _Header({this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          BackToHomeButton(onPressed: onBack!),
          const SizedBox(width: 12),
        ],
        const Text(
          'Kegiatan',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.workshopText,
          ),
        ),
      ],
    );
  }
}

Widget _metaRow(double rating, int reviewCount, String duration, String price) {
  const small = TextStyle(fontSize: 14, color: AppColors.workshopMuted);

  return Wrap(
    spacing: 10,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (reviewCount > 0) ...[
        const Icon(Icons.star, size: 18, color: AppColors.workshopPrimary),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.workshopPrimary,
          ),
        ),
        Text('($reviewCount ulasan)', style: small),
      ],
      Text('\u00B7 $duration', style: small),
      Text(
        '\u00B7 $price',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.workshopPrimary,
        ),
      ),
    ],
  );
}

class _WorkshopCard extends StatelessWidget {
  final Workshop workshop;
  final VoidCallback onOpen;

  const _WorkshopCard({required this.workshop, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final w = workshop;

    return Container(
      margin: const EdgeInsets.only(top: 22),
      decoration: BoxDecoration(
        color: AppColors.workshopSurface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ArtImage(
                path: w.image,
                height: 220,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Pill(
                  text: w.category,
                  icon: Icons.brush_outlined,
                  background: Colors.white,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _metaRow(w.rating, w.reviewCount, w.duration, 'Harga belum tersedia'),
                const SizedBox(height: 10),
                Text(
                  w.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.workshopText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  w.summary,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.workshopMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in w.tags) Pill(text: t, fontSize: 13)
                  ],
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Lihat Detail Sesi',
                  icon: Icons.arrow_forward,
                  onPressed: onOpen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TourCard extends StatelessWidget {
  final Tour tour;
  final VoidCallback onOpenRoute;

  const _TourCard({required this.tour, required this.onOpenRoute});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 22),
      decoration: BoxDecoration(
        color: AppColors.workshopSurface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ArtImage(
                path: tour.image,
                height: 220,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Pill(
                  text: tour.category,
                  icon: Icons.explore_outlined,
                  background: Colors.white,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _metaRow(
                  tour.rating,
                  tour.reviewCount,
                  tour.duration,
                  tour.priceLabel,
                ),
                const SizedBox(height: 10),
                Text(
                  tour.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.workshopText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tour.summary,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.workshopMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in tour.tags) Pill(text: t, fontSize: 13),
                  ],
                ),
                const SizedBox(height: 20),
                SoftButton(
                  label: 'Lihat Rute Tour',
                  icon: Icons.arrow_forward,
                  onPressed: onOpenRoute,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote();

  @override
  Widget build(BuildContext context) {
    return Block(
      color: AppColors.successSoft,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFCFE3C8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.groups_outlined,
                color: AppColors.success, size: 28),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Didampingi Pengrajin Asli',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Jadwal dan kapasitas mengikuti data backend. Harga dan pendaftaran belum tersedia melalui API.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.success,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
