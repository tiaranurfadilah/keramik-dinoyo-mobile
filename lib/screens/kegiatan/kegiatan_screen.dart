import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/workshop.dart';
import '../../data/repositories/workshop_repository.dart';
import '../../theme/kegiatan_theme.dart';
import '../../utils/formatters.dart';
import '../../viewmodels/kegiatan_viewmodel.dart';
import '../../widgets/kegiatan_widgets.dart';
import '../../widgets/tab_back_button.dart';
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
      backgroundColor: KColors.background,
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
                color: KColors.text,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Rasakan pengalaman membuat keramik secara langsung dari tangan para maestro.',
              style: TextStyle(fontSize: 16, color: KColors.muted, height: 1.5),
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
          TabBackButton(onTap: onBack!),
          const SizedBox(width: 12),
        ],
        const Text(
          'Kegiatan',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: KColors.text,
          ),
        ),
      ],
    );
  }
}

Widget _metaRow(double rating, int reviewCount, String duration, String price) {
  const small = TextStyle(fontSize: 14, color: KColors.muted);

  return Wrap(
    spacing: 10,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Icon(Icons.star, size: 18, color: KColors.primary),
      Text(
        rating.toStringAsFixed(1),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: KColors.primary,
        ),
      ),
      Text('($reviewCount+ ulasan)', style: small),
      Text('\u00B7 $duration', style: small),
      Text(
        '\u00B7 $price',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: KColors.primary,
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
        color: KColors.surface,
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
                _metaRow(w.rating, w.reviewCount, w.duration, rupiah(w.price)),
                const SizedBox(height: 10),
                Text(
                  w.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: KColors.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  w.summary,
                  style: const TextStyle(
                    fontSize: 16,
                    color: KColors.muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final t in w.tags) Pill(text: t, fontSize: 13)],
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
        color: KColors.surface,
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
                    color: KColors.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tour.summary,
                  style: const TextStyle(
                    fontSize: 16,
                    color: KColors.muted,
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
      color: KColors.greenSoft,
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
            child: const Icon(Icons.groups_outlined, color: KColors.green, size: 28),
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
                    color: KColors.green,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Setiap sesi workshop dipandu langsung oleh perajin lokal Dinoyo untuk melestarikan tradisi kriya Malang yang telah berlangsung lebih dari setengah abad.',
                  style: TextStyle(
                    fontSize: 15,
                    color: KColors.green,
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
