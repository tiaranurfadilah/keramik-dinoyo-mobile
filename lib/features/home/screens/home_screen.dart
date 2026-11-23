import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/home/viewmodels/home_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/beri_ulasan_screen.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/detail_workshop_screen.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/ulasan_anda_screen.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/screens/product/product_detail_screen.dart';
import 'package:keramik_dinoyo_mobile/features/home/screens/cari_keramik_sheet.dart';
import 'package:keramik_dinoyo_mobile/features/home/screens/cerita_dinoyo_screen.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/viewmodels/dinoyo_ai_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/widgets/dinoyo_ai_chat_sheet.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/widgets/dinoyo_ai_floating_button.dart';

class HomeScreen extends StatelessWidget {
  /// Pindah tab bawah (0 Home, 1 Jelajah, 2 Kegiatan, 3 Profil).
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HomeViewModel>(
      create: (ctx) => HomeViewModel(
        auth: ctx.read<AuthRepository>(),
        workshops: ctx.read<WorkshopRepository>(),
        catalog: ctx.read<CatalogRepository>(),
      ),
      child: _HomeView(onNavigate: onNavigate),
    );
  }
}

class _HomeView extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const _HomeView({required this.onNavigate});

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // Buka layar lain, lalu segarkan Home saat kembali.
  Future<void> _push(BuildContext context, Widget page) async {
    final vm = context.read<HomeViewModel>();

    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );

    vm.refresh();
  }

  Future<void> _openMaps(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=Kampung+Keramik+Dinoyo+Malang',
    );

    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }

    if (!ok && context.mounted) {
      _toast(context, 'Tidak dapat membuka Google Maps.');
    }
  }

  void _openSearch(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const CariKeramikSheet(),
    );
  }

  void _openDinoyoAi(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        builder: (context, scrollController) => ChangeNotifierProvider(
          create: (_) => DinoyoAiViewModel(),
          child: DinoyoAiChatSheet(scrollController: scrollController),
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context, HomeViewModel vm) {
    final notices = vm.notices;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width,
        maxWidth: MediaQuery.of(context).size.width,
        minHeight: MediaQuery.of(context).size.height * 0.4,
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Notifikasi',
                style: AppText.sans(size: 20, weight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (notices.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.notifications_none,
                          size: 44,
                          color: AppColors.muted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Belum ada notifikasi baru.',
                          style: AppText.sans(size: 14, color: AppColors.brown),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pendaftaran workshop dan ulasanmu muncul di sini.',
                          textAlign: TextAlign.center,
                          style: AppText.sans(size: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView(
                    children: [
                      for (final n in notices)
                        _NoticeTile(
                          icon: n.kind == NoticeKind.registration
                              ? Icons.event_available_outlined
                              : Icons.rate_review_outlined,
                          title: n.title,
                          text: n.text,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    return Stack(
      children: [
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 12, bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _pad(_buildTopBar(context, vm)),
                const SizedBox(height: 18),
                _pad(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${vm.firstName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(
                          size: 26,
                          weight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Yuk, kenal lebih dekat dengan Kampung Keramik Dinoyo.',
                        style: AppText.sans(
                          size: 15,
                          color: AppColors.brown,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _pad(_buildHero()),
                const SizedBox(height: 28),
                _buildActivities(context),
                const SizedBox(height: 28),
                _buildHighlights(context, vm),
                const SizedBox(height: 20),
                _pad(_buildStoryCard(context)),
                const SizedBox(height: 28),
                _buildProducts(context, vm),
                const SizedBox(height: 28),
                _pad(_buildSearchCard(context)),
                const SizedBox(height: 16),
                _pad(_buildRatingCard(context, vm)),
                const SizedBox(height: 16),
                _pad(_buildVisitCard(context)),
              ],
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 14,
          child: SafeArea(
            top: false,
            child: DinoyoAiFloatingButton(
              onPressed: () => _openDinoyoAi(context),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Bagian atas ----------
  Widget _buildTopBar(BuildContext context, HomeViewModel vm) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const LogoMark(size: 34),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kampung Wisata',
              style: AppText.sans(
                size: 12,
                weight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            Text('Home',
                style: AppText.sans(size: 22, weight: FontWeight.w800)),
          ],
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: () => _showNotifications(context, vm),
          icon: const Icon(Icons.notifications_none, size: 26),
          color: AppColors.ink,
        ),
        const SizedBox(width: 4),
        Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onNavigate(3),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.person_outline, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Banner ----------
  Widget _buildHero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: SizedBox(
        height: 270,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AssetPic('assets/images/home.png'),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33000000), Color(0xB8000000)],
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
                    'Warisan budaya Malang',
                    style: AppText.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: AppColors.peach,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dari Tanah Menjadi Cerita',
                    style: AppText.serif(
                      size: 28,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kenali karya, pengrajin, dan pengalaman keramik.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sans(
                      size: 14,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Mulai Jelajah',
                    showArrow: true,
                    expand: false,
                    height: 44,
                    fontSize: 14,
                    onPressed: () => onNavigate(1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Yang bisa kamu lakukan (geser ke kiri) ----------
  Widget _buildActivities(BuildContext context) {
    final items = <_Activity>[
      _Activity(
        icon: Icons.palette_outlined,
        tint: AppColors.peach,
        iconColor: AppColors.primary,
        title: 'Workshop',
        description: 'Buat keramik bersama pengrajin.',
        onTap: () => onNavigate(2),
      ),
      _Activity(
        icon: Icons.storefront_outlined,
        tint: AppColors.sage,
        iconColor: AppColors.sageDark,
        title: 'Jelajah',
        description: 'Temukan karya dan toko lokal.',
        onTap: () => onNavigate(1),
      ),
      _Activity(
        icon: Icons.place_outlined,
        tint: AppColors.peach,
        iconColor: AppColors.primary,
        title: 'Kunjungi',
        description: 'Lihat rute ke Dinoyo.',
        onTap: () => _openMaps(context),
      ),
      _Activity(
        icon: Icons.rate_review_outlined,
        tint: AppColors.sage,
        iconColor: AppColors.sageDark,
        title: 'Ulasan',
        description: 'Ceritakan pengalamanmu.',
        onTap: () => _push(context, const BeriUlasanScreen()),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pad(const _SectionHeader(title: 'Yang bisa kamu lakukan')),
        const SizedBox(height: 14),
        SizedBox(
          height: 154,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) => SizedBox(
              width: 156,
              child: _ActivityCard(item: items[i]),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Kegiatan pilihan (geser ke kiri) ----------
  Widget _buildHighlights(BuildContext context, HomeViewModel vm) {
    final cards = <Widget>[
      for (final w in vm.workshops)
        _HighlightCard(
          image: w.image,
          label: 'Workshop',
          title: w.title,
          meta: '${w.duration} \u00B7 ${rupiah(w.price)}',
          onTap: () => _push(context, DetailWorkshopScreen(workshop: w)),
        ),
      _HighlightCard(
        image: vm.tour.image,
        label: 'Jelajah kampung',
        title: vm.tour.title,
        meta: '${vm.tour.duration} \u00B7 ${vm.tour.priceLabel}',
        onTap: () => onNavigate(2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pad(
          _SectionHeader(
            title: 'Kegiatan pilihan',
            action: 'Lihat semua',
            onAction: () => onNavigate(2),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 236,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: cards.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, i) => SizedBox(width: 260, child: cards[i]),
          ),
        ),
      ],
    );
  }

  // ---------- Cerita Dinoyo ----------
  Widget _buildStoryCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _push(
        context,
        CeritaDinoyoScreen(onSeeActivities: () => onNavigate(2)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: const AssetPic(
                'assets/images/home2.png',
                width: 84,
                height: 104,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cerita Dinoyo',
                    style: AppText.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dari tanah liat hingga menjadi identitas Dinoyo.',
                    style: AppText.sans(
                      size: 18,
                      weight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Baca cerita',
                        style: AppText.sans(
                          size: 14,
                          weight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Temukan karya (geser ke kiri) ----------
  Widget _buildProducts(BuildContext context, HomeViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _pad(
          _SectionHeader(
            title: 'Temukan karya',
            action: 'Lihat semua',
            onAction: () => onNavigate(1),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 262,
          child: vm.isLoadingProducts
              ? const Center(child: CircularProgressIndicator())
              : vm.productsError != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              vm.productsError!,
                              textAlign: TextAlign.center,
                              style: AppText.sans(
                                  size: 12, color: AppColors.brown),
                            ),
                          ),
                          TextButton(
                            onPressed: vm.loadFeaturedProducts,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    )
                  : vm.products.isEmpty
                      ? Center(
                          child: Text(
                            'Belum ada produk.',
                            style:
                                AppText.sans(size: 14, color: AppColors.brown),
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: vm.products.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 14),
                          itemBuilder: (context, i) => SizedBox(
                            width: 170,
                            child: _ProductCard(
                              product: vm.products[i],
                              onTap: () => _push(
                                context,
                                ProductDetailScreen(product: vm.products[i]),
                              ),
                            ),
                          ),
                        ),
        ),
      ],
    );
  }

  // ---------- Cari keramik ----------
  Widget _buildSearchCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        color: AppColors.peach,
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -44,
              child: Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  color: Color(0x1AA23B15),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.search,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cari keramik',
                          style:
                              AppText.sans(size: 20, weight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih kategori dan anggaran, lalu lihat karya yang cocok untukmu.',
                    style: AppText.sans(
                      size: 14,
                      color: AppColors.brown,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => _openSearch(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.tune, size: 20),
                      label: Text(
                        'Mulai cari',
                        style: AppText.sans(
                          size: 15,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Rating ----------
  Widget _buildRatingCard(BuildContext context, HomeViewModel vm) {
    final mine = vm.myReviews;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: Color(0xFFE8820C), size: 28),
              const SizedBox(width: 8),
              Text(
                '${vm.averageRating.toStringAsFixed(1)} / 5',
                style: AppText.sans(size: 26, weight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                '${vm.reviewCount} ulasan pengunjung',
                style: AppText.sans(size: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            mine.isEmpty
                ? 'Kamu belum menulis ulasan. Ceritakan pengalamanmu setelah berkunjung.'
                : mine.first.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppText.sans(
              size: 14,
              color: AppColors.brown,
              height: 1.5,
              style: mine.isEmpty ? FontStyle.normal : FontStyle.italic,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => _push(context, const UlasanAndaScreen()),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ulasan saya',
                    style: AppText.sans(
                      size: 14,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Kunjungi ----------
  Widget _buildVisitCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Kunjungi Kampung Keramik Dinoyo',
                  style: AppText.sans(
                    size: 22,
                    weight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.sage,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.place_outlined,
                  color: AppColors.sageDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Jl. MT Haryono No. 336, Dinoyo, Malang',
            style: AppText.sans(size: 14, color: AppColors.brown),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Positioned.fill(
                    child: AssetPic(
                      'assets/images/map.png',
                      fallbackColor: Color(0xFFE4EAE0),
                      fallbackIcon: Icons.map_outlined,
                      fallbackIconSize: 40,
                      fallbackIconColor: Color(0xFFA9B8A5),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.place,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Kampung Dinoyo',
                          style:
                              AppText.sans(size: 13, weight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton.icon(
              onPressed: () => _openMaps(context),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.field,
                foregroundColor: AppColors.brown,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.map_outlined, size: 20),
              label: Text(
                'Buka Google Maps',
                style: AppText.sans(
                  size: 15,
                  weight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================= Widget kecil =======================

Widget _pad(Widget child) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: child,
  );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppText.sans(size: 21, weight: FontWeight.w800),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Row(
              children: [
                Text(
                  action!,
                  style: AppText.sans(
                    size: 14,
                    weight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Activity {
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _Activity({
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.onTap,
  });
}

class _ActivityCard extends StatelessWidget {
  final _Activity item;

  const _ActivityCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.tint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, size: 22, color: item.iconColor),
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                style: AppText.sans(size: 16, weight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.sans(
                  size: 13,
                  color: AppColors.brown,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final String image;
  final String label;
  final String title;
  final String meta;
  final VoidCallback onTap;

  const _HighlightCard({
    required this.image,
    required this.label,
    required this.title,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: AssetPic(image),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppText.sans(
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sans(size: 17, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: AppText.sans(size: 13, color: AppColors.brown),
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

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: double.infinity,
                    child: AssetPic(product.image),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.category,
                style: AppText.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.sans(size: 16, weight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(product.price),
                style: AppText.sans(
                  size: 16,
                  weight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _NoticeTile({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.peach,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.sans(size: 15, weight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: AppText.sans(
                    size: 13,
                    color: AppColors.brown,
                    height: 1.4,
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
