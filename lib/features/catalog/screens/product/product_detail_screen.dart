import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/viewmodels/product_detail_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/screens/explore/detail_studio_toko.dart';
import 'package:keramik_dinoyo_mobile/features/profile/screens/hubungi_kontak_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _productFuture;

  @override
  void initState() {
    super.initState();
    _productFuture = _loadProduct();
  }

  Future<Product> _loadProduct() {
    final id = widget.product.id;
    if (id == null) return Future.value(widget.product);
    return context.read<CatalogRepository>().fetchProduct(id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: _productFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Produk')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() {
                        _productFuture = _loadProduct();
                      }),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Produk')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return Provider<ProductDetailViewModel>(
          create: (ctx) => ProductDetailViewModel(
            product: snapshot.data!,
            catalog: ctx.read<CatalogRepository>(),
          ),
          child: const _ProductDetailView(),
        );
      },
    );
  }
}

IconData _specIcon(SpecKind kind) {
  switch (kind) {
    case SpecKind.category:
      return Icons.landscape_outlined;
    case SpecKind.stock:
      return Icons.local_cafe_outlined;
    case SpecKind.shop:
      return Icons.brush_outlined;
    case SpecKind.availability:
      return Icons.tune_outlined;
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView();

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ProductDetailViewModel>();
    final product = vm.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: Text(
          'Detail Produk',
          style: AppText.sans(size: 18, weight: FontWeight.w800),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Hero(vm: vm),
            const SizedBox(height: 20),
            Text(
              product.category,
              style: AppText.sans(
                size: 12,
                weight: FontWeight.w800,
                color: AppColors.primary,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.name,
              style: AppText.sans(size: 28, weight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  vm.priceText,
                  style: AppText.sans(
                    size: 24,
                    weight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                _RatingSummary(vm: vm),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: AppColors.sageDark,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    product.stock > 0 ? 'Stok tersedia' : 'Stok habis',
                    style: AppText.sans(
                      size: 12,
                      weight: FontWeight.w800,
                      color: AppColors.sageDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Tentang karya',
              style: AppText.sans(size: 20, weight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              product.description.isEmpty ? vm.tagline : product.description,
              style:
                  AppText.sans(size: 15, color: AppColors.brown, height: 1.65),
            ),
            const SizedBox(height: 28),
            Text('Detail',
                style: AppText.sans(size: 21, weight: FontWeight.w700)),
            const SizedBox(height: 12),
            _SpecGrid(specs: vm.specs),
            const SizedBox(height: 28),
            Text('Dibuat oleh',
                style: AppText.sans(size: 21, weight: FontWeight.w700)),
            const SizedBox(height: 12),
            _ArtisanCard(vm: vm),
          ],
        ),
      ),
      bottomNavigationBar: _PurchaseBar(vm: vm),
    );
  }
}

class _Hero extends StatelessWidget {
  final ProductDetailViewModel vm;

  const _Hero({required this.vm});

  @override
  Widget build(BuildContext context) {
    final product = vm.product;

    final fallback = switch (product.name) {
      'Mug Dinoyo' => (const Color(0xFFE9D4C0), Icons.local_cafe_outlined),
      'Vas Meja' => (const Color(0xFFE7E1D7), Icons.yard_outlined),
      'Piring Saji' => (const Color(0xFFE8DCC9), Icons.dinner_dining_outlined),
      _ => (const Color(0xFFE5DDCF), Icons.spa_outlined),
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AssetPic(
              product.image,
              fallbackColor: fallback.$1,
              fallbackIcon: fallback.$2,
              fallbackIconSize: 80,
              fallbackIconColor: AppColors.brown.withValues(alpha: 0.55),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  vm.badgeText,
                  style: AppText.sans(size: 12, weight: FontWeight.w800),
                ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 14, color: AppColors.primary),
                    const SizedBox(width: 3),
                    Text(
                      vm.ratingText,
                      style: AppText.sans(size: 11, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingSummary extends StatelessWidget {
  final ProductDetailViewModel vm;

  const _RatingSummary({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star, size: 18, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          vm.ratingText,
          style: AppText.sans(size: 16, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SpecGrid extends StatelessWidget {
  final List<ProductSpec> specs;

  const _SpecGrid({required this.specs});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: specs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 128,
      ),
      itemBuilder: (context, index) {
        final spec = specs[index];

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(_specIcon(spec.kind),
                    size: 18, color: AppColors.primary),
              ),
              const Spacer(),
              Text(
                spec.label,
                style: AppText.sans(size: 12, color: AppColors.brown),
              ),
              const SizedBox(height: 3),
              Text(
                spec.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.sans(size: 15, weight: FontWeight.w700),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArtisanCard extends StatelessWidget {
  final ProductDetailViewModel vm;

  const _ArtisanCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final product = vm.product;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DetailStudioTokoScreen(
              artisanName: product.shopName,
              selectedProduct: product,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 78,
                      height: 78,
                      color: const Color(0xFFE8D8CA),
                      child: const Icon(
                        Icons.storefront_outlined,
                        size: 40,
                        color: AppColors.brown,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vm.studio.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppText.sans(size: 17, weight: FontWeight.w800),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                size: 15, color: AppColors.primary),
                            const SizedBox(width: 3),
                            Text(
                              vm.ratingText,
                              style: AppText.sans(
                                size: 12,
                                weight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 9),
                            const Icon(
                              Icons.place_outlined,
                              size: 14,
                              color: AppColors.brown,
                            ),
                            Expanded(
                              child: Text(
                                'Dinoyo, Malang',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.sans(
                                    size: 12, color: AppColors.brown),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Mendedikasikan karya keramik khas Dinoyo dengan teknik tradisional.',
                style: AppText.sans(
                    size: 13, color: AppColors.brown, height: 1.45),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Lihat pengrajin',
                    style: AppText.sans(
                      size: 14,
                      weight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward,
                      size: 17, color: AppColors.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PurchaseBar extends StatelessWidget {
  final ProductDetailViewModel vm;

  const _PurchaseBar({required this.vm});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Harga',
                    style: AppText.sans(size: 12, color: AppColors.brown),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      vm.priceText,
                      style: AppText.sans(size: 25, weight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ArtisanContactScreen(product: vm.product),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.chat_outlined, size: 19),
                  label: Text(
                    'Hubungi pengrajin',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
