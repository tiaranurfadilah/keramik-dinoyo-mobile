import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/viewmodels/studio_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/detail_workshop_screen.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/screens/product/product_detail_screen.dart';
import 'package:keramik_dinoyo_mobile/features/profile/screens/hubungi_kontak_screen.dart';

class DetailStudioTokoScreen extends StatelessWidget {
  final String artisanName;
  final Product? selectedProduct;

  const DetailStudioTokoScreen({
    super.key,
    required this.artisanName,
    this.selectedProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Provider<StudioViewModel>(
      create: (ctx) => StudioViewModel(
        artisanName: artisanName,
        selectedProduct: selectedProduct,
        catalog: ctx.read<CatalogRepository>(),
        workshops: ctx.read<WorkshopRepository>(),
      ),
      child: const _StudioView(),
    );
  }
}

class _StudioView extends StatelessWidget {
  const _StudioView();

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _copy(BuildContext context) async {
    await context.read<StudioViewModel>().copyInfo();

    if (!context.mounted) return;
    _snack(context, 'Informasi studio berhasil disalin.');
  }

  Future<void> _openMap(BuildContext context) async {
    final ok = await context.read<StudioViewModel>().openMap();

    if (!ok && context.mounted) {
      _snack(context, 'Tidak dapat membuka peta studio.');
    }
  }

  void _contact(BuildContext context, StudioViewModel vm) {
    final product = vm.contactProduct;

    if (product == null) {
      _snack(context, 'Studio ini belum punya karya untuk ditanyakan.');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArtisanContactScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<StudioViewModel>();
    final workshop = vm.workshop;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Detail Studio Toko',
          style: AppText.sans(size: 19, weight: FontWeight.w700),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: AppColors.workshopText),
        ),
        actions: [
          IconButton(
            tooltip: 'Salin informasi studio',
            onPressed: () => _copy(context),
            icon:
                const Icon(Icons.share_outlined, color: AppColors.workshopText),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(context, vm),
            const SizedBox(height: 22),
            _buildAbout(vm),
            const SizedBox(height: 26),
            _buildProducts(context, vm),
            if (workshop != null) ...[
              const SizedBox(height: 22),
              _buildWorkshop(context, workshop),
            ],
            const SizedBox(height: 22),
            _buildReviews(vm),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, StudioViewModel vm) {
    final studio = vm.studio;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 270,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AssetPic(
                  studio.image.isEmpty
                      ? 'assets/images/home.png'
                      : studio.image,
                  fallbackColor: const Color(0xFFE8D8CA),
                  fallbackIcon: Icons.storefront_outlined,
                  fallbackIconSize: 76,
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      studio.label,
                      style: AppText.sans(size: 11, weight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < studio.chips.length; i++)
                      _InfoPill(
                        label: studio.chips[i],
                        color:
                            i == 0 ? AppColors.sage : const Color(0xFFEFE7DF),
                        foreground:
                            i == 0 ? AppColors.sageDark : AppColors.brown,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  studio.displayName,
                  style: AppText.sans(size: 21, weight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 14,
                  runSpacing: 7,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _MetaItem(
                      icon: Icons.star,
                      iconColor: AppColors.primary,
                      text: vm.ratingText,
                    ),
                    _MetaItem(
                      icon: Icons.place_outlined,
                      text: studio.address ?? 'Dinoyo, Malang',
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                const _MetaItem(
                  icon: Icons.access_time,
                  text: '08.00\u201317.00 WIB',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _HeroButton(
                        label: 'Hubungi',
                        icon: Icons.message_outlined,
                        primary: true,
                        onTap: () => _contact(context, vm),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HeroButton(
                        label: 'Peta Studio',
                        icon: Icons.explore_outlined,
                        onTap: () => _openMap(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbout(StudioViewModel vm) {
    final studio = vm.studio;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tentang Pengrajin',
                style: AppText.sans(size: 18, weight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            studio.about,
            style: AppText.sans(size: 14, color: AppColors.brown, height: 1.55),
          ),
          if (studio.features.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in studio.features)
                  _InfoPill(
                    label: f,
                    color: const Color(0xFFECE8E3),
                    foreground: AppColors.workshopText,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProducts(BuildContext context, StudioViewModel vm) {
    final items = vm.products;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Karya studio',
                    style: AppText.sans(size: 19, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Koleksi keramik pilihan langsung dari studio.',
                    style: AppText.sans(size: 12, color: AppColors.brown),
                  ),
                ],
              ),
            ),
            Text(
              '${items.length} koleksi',
              style: AppText.sans(
                size: 12,
                weight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Studio ini belum menambahkan karya.',
              textAlign: TextAlign.center,
              style: AppText.sans(size: 13, color: AppColors.brown),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              mainAxisExtent: 250,
            ),
            itemBuilder: (context, index) => _StudioProductCard(
              product: items[index],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(product: items[index]),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWorkshop(BuildContext context, Workshop workshop) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lokakarya di studio ini',
            style: AppText.sans(
              size: 12,
              weight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            workshop.title,
            style: AppText.sans(
              size: 19,
              weight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            workshop.summary,
            style: AppText.sans(size: 14, color: Colors.white, height: 1.45),
          ),
          const SizedBox(height: 6),
          Text(
            '${workshop.duration} \u00B7 Harga belum tersedia',
            style: AppText.sans(
              size: 13,
              weight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DetailWorkshopScreen(workshop: workshop),
              ),
            ),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: Text(
              'Lihat lokakarya',
              style: AppText.sans(
                size: 13,
                weight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviews(StudioViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ulasan pengunjung',
                style: AppText.sans(size: 18, weight: FontWeight.w800),
              ),
            ),
            const Icon(Icons.star, size: 18, color: AppColors.primary),
            const SizedBox(width: 3),
            Text(
              vm.rating.toStringAsFixed(1),
              style: AppText.sans(size: 17, weight: FontWeight.w800),
            ),
            Text('/5',
                style: AppText.sans(size: 12, color: AppColors.workshopMuted)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            'Penilaian dirangkum dari ${vm.reviewCount} ulasan pada koleksi studio.',
            style: AppText.sans(size: 13, color: AppColors.brown, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color foreground;

  const _InfoPill({
    required this.label,
    required this.color,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style:
            AppText.sans(size: 11, weight: FontWeight.w700, color: foreground),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color iconColor;

  const _MetaItem({
    required this.icon,
    required this.text,
    this.iconColor = AppColors.brown,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 4),
        Text(text, style: AppText.sans(size: 12, color: AppColors.brown)),
      ],
    );
  }
}

class _HeroButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const _HeroButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              primary ? AppColors.primary : const Color(0xFFE9E5E0),
          foregroundColor: primary ? Colors.white : AppColors.workshopText,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: const StadiumBorder(),
        ),
        icon: Icon(
          icon,
          size: 17,
          color: primary ? Colors.white : AppColors.primary,
        ),
        label: Text(
          label,
          style: AppText.sans(
            size: 13,
            weight: FontWeight.w700,
            color: primary ? Colors.white : AppColors.workshopText,
          ),
        ),
      ),
    );
  }
}

class _StudioProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _StudioProductCard({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.field,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AssetPic(
                    product.image,
                    fallbackColor: const Color(0xFFE9D4C0),
                    fallbackIcon: Icons.local_cafe_outlined,
                    fallbackIconSize: 42,
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        product.category,
                        style: AppText.sans(
                          size: 10,
                          weight: FontWeight.w700,
                          color: AppColors.brown,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppText.sans(size: 13, weight: FontWeight.w700),
                        ),
                      ),
                      if (product.rating > 0) ...[
                        const Icon(Icons.star,
                            size: 13, color: AppColors.primary),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style:
                              AppText.sans(size: 10, weight: FontWeight.w700),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(product.price),
                    style: AppText.sans(
                      size: 15,
                      weight: FontWeight.w800,
                      color: AppColors.primary,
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
}
