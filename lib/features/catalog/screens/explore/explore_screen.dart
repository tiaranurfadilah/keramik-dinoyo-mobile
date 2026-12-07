import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/studio.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/viewmodels/explore_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/screens/product/product_detail_screen.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/viewmodels/dinoyo_ai_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/widgets/dinoyo_ai_chat_sheet.dart';
import 'detail_studio_toko.dart';

class ExploreScreen extends StatelessWidget {
  /// Dipanggil saat tombol kembali ditekan (pindah ke tab Home).
  final VoidCallback? onBack;

  const ExploreScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ExploreViewModel>(
      create: (ctx) =>
          ExploreViewModel(ctx.read<CatalogRepository>())..loadInitial(),
      child: _ExploreView(onBack: onBack),
    );
  }
}

class _ExploreView extends StatefulWidget {
  final VoidCallback? onBack;

  const _ExploreView({this.onBack});

  @override
  State<_ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<_ExploreView> {
  final _searchController = TextEditingController();
  final _pageController = TextEditingController(text: '1');
  final _pageControllerFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    _pageControllerFocus.dispose();
    super.dispose();
  }

  void _goToPage(ExploreViewModel vm, String value) {
    final requestedPage = int.tryParse(value);
    if (requestedPage == null) {
      _pageController.text = '${vm.page}';
      return;
    }

    final page = requestedPage.clamp(1, vm.totalPages).toInt();
    _pageController.text = '$page';
    vm.goToPage(page);
  }

  void _showSort() {
    final vm = context.read<ExploreViewModel>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Urutkan karya',
                style: AppText.sans(size: 20, weight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              _SortTile(
                label: 'Rekomendasi',
                selected: !vm.sortByPrice,
                onTap: () {
                  vm.setSortByPrice(false);
                  Navigator.pop(sheetContext);
                },
              ),
              _SortTile(
                label: 'Harga terendah',
                selected: vm.sortByPrice,
                onTap: () {
                  vm.setSortByPrice(true);
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _openStudio(Studio studio) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailStudioTokoScreen(artisanName: studio.name),
      ),
    );
  }

  void _openDinoyoAi() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => AnimatedPadding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          builder: (context, scrollController) => ChangeNotifierProvider(
            create: (_) => DinoyoAiViewModel(),
            child: DinoyoAiChatSheet(scrollController: scrollController),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();

    final visibleProducts = vm.visibleProducts;
    final visibleStudios = vm.visibleStudios;
    if (!_pageControllerFocus.hasFocus &&
        _pageController.text != '${vm.page}') {
      _pageController.text = '${vm.page}';
    }

    final showProducts = vm.showProducts &&
        (visibleProducts.isNotEmpty ||
            vm.filter == ExploreFilter.products ||
            vm.isLoading ||
            vm.error != null);
    final showStudios = vm.showStudios &&
        (visibleStudios.isNotEmpty ||
            vm.filter == ExploreFilter.studios ||
            vm.isLoadingStudios ||
            vm.studiosError != null);
    final canSeeAll = vm.filter == ExploreFilter.all;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: vm.refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const LogoMark(size: 34),
                        const SizedBox(width: 10),
                        Text(
                          'Jelajah',
                          style:
                              AppText.sans(size: 22, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Notifikasi',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Belum ada notifikasi baru.'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.notifications_none, size: 25),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'SENTRA DINOYO MALANG',
                style: AppText.sans(
                  size: 12,
                  weight: FontWeight.w800,
                  color: AppColors.primary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Jelajah',
                style: AppText.sans(size: 34, weight: FontWeight.w800),
              ),
              Text(
                'Temukan karya dan kenali pengrajin Dinoyo.',
                style: AppText.sans(
                    size: 15, color: AppColors.brown, height: 1.45),
              ),
              const SizedBox(height: 20),
              _buildSearch(),
              const SizedBox(height: 16),
              _buildFilterChips(vm),
              if (showProducts) ...[
                const SizedBox(height: 16),
                _SectionHeading(
                  title: 'Karya keramik',
                  subtitle: 'Karya dari tangan pengrajin lokal.',
                  action: canSeeAll ? 'Lihat semua' : null,
                  onAction: () => vm.setFilter(ExploreFilter.products),
                ),
                const SizedBox(height: 14),
                _buildProducts(vm, visibleProducts),
              ],
              if (showStudios) ...[
                const SizedBox(height: 30),
                _SectionHeading(
                  title: 'Kenal pengrajinnya',
                  subtitle: 'Di balik setiap karya ada tangan dan cerita.',
                  action: canSeeAll ? 'Lihat semua' : null,
                  onAction: () => vm.setFilter(ExploreFilter.studios),
                ),
                const SizedBox(height: 14),
                _buildStudios(vm, visibleStudios),
              ],
              const SizedBox(height: 26),
              _buildAiCard(),
              if (vm.noResults) ...[
                const SizedBox(height: 24),
                _buildEmptyState(vm),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => context.read<ExploreViewModel>().setQuery(value),
      textInputAction: TextInputAction.search,
      style: AppText.sans(size: 15),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.field,
        hintText: 'Cari keramik, toko, atau pengrajin...',
        hintStyle: AppText.sans(size: 14, color: AppColors.muted),
        prefixIcon: const Icon(Icons.search, color: AppColors.brown),
        suffixIcon: IconButton(
          tooltip: 'Urutkan karya',
          onPressed: _showSort,
          icon: const Icon(Icons.tune, color: AppColors.brown),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildAiCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome,
            size: 24,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum tahu mau pilih apa?',
                  style: AppText.sans(size: 15, weight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cari dengan AI sesuai gayamu',
                  style: AppText.sans(size: 12, color: AppColors.brown),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _openDinoyoAi,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              minimumSize: const Size(0, 42),
              shape: const StadiumBorder(),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Cari AI'),
                SizedBox(width: 4),
                Icon(Icons.auto_awesome, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(ExploreViewModel vm) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'Semua',
            icon: Icons.grid_view_rounded,
            selected: vm.filter == ExploreFilter.all,
            onTap: () => vm.setFilter(ExploreFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Karya',
            icon: Icons.spa_outlined,
            selected: vm.filter == ExploreFilter.products,
            onTap: () => vm.setFilter(ExploreFilter.products),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Pengrajin',
            icon: Icons.handyman_outlined,
            selected: vm.filter == ExploreFilter.studios,
            onTap: () => vm.setFilter(ExploreFilter.studios),
          ),
        ],
      ),
    );
  }

  Widget _buildProducts(ExploreViewModel vm, List<Product> items) {
    if (vm.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.error != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              vm.error!,
              textAlign: TextAlign.center,
              style: AppText.sans(size: 14, color: AppColors.brown),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: vm.loadProducts,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) return const SizedBox.shrink();
    final displayedItems =
        vm.filter == ExploreFilter.all ? items.take(4).toList() : items;
    final showPagination =
        vm.filter == ExploreFilter.products && vm.totalPages > 1;

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayedItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 278,
          ),
          itemBuilder: (context, index) {
            final product = displayedItems[index];

            return _ProductCard(
              product: product,
              saved: vm.isSaved(product),
              onSave: () => vm.toggleSaved(product),
              onTap: () => _openProduct(product),
            );
          },
        ),
        if (showPagination) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Halaman sebelumnya',
                onPressed: vm.isLoading || vm.page <= 1
                    ? null
                    : () => vm.goToPage(vm.page - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              SizedBox(
                width: 68,
                child: TextField(
                  controller: _pageController,
                  focusNode: _pageControllerFocus,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  textInputAction: TextInputAction.go,
                  decoration: const InputDecoration(
                    labelText: 'Halaman',
                    isDense: true,
                    counterText: '',
                  ),
                  maxLength: 6,
                  onSubmitted: (value) => _goToPage(vm, value),
                ),
              ),
              const SizedBox(width: 8),
              Text('dari ${vm.totalPages}'),
              IconButton(
                tooltip: 'Halaman berikutnya',
                onPressed: vm.isLoading || vm.page >= vm.totalPages
                    ? null
                    : () => vm.goToPage(vm.page + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildStudios(ExploreViewModel vm, List<Studio> items) {
    if (vm.isLoadingStudios) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.studiosError != null) {
      return Column(
        children: [
          Text(
            vm.studiosError!,
            textAlign: TextAlign.center,
            style: AppText.sans(size: 13, color: AppColors.error),
          ),
          TextButton(
            onPressed: vm.loadStudios,
            child: const Text('Coba lagi'),
          ),
        ],
      );
    }

    if (items.isEmpty) return const SizedBox.shrink();

    final displayedItems =
        vm.filter == ExploreFilter.all ? items.take(2).toList() : items;

    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: displayedItems.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) => _StudioCard(
          studio: displayedItems[index],
          onTap: () => _openStudio(displayedItems[index]),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ExploreViewModel vm) {
    final query = vm.rawQuery.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        query.isEmpty
            ? 'Belum ada hasil untuk pilihan ini.'
            : 'Tidak ada hasil untuk \u201C$query\u201D. Coba kata kunci lain.',
        textAlign: TextAlign.center,
        style: AppText.sans(size: 14, color: AppColors.brown),
      ),
    );
  }
}

class _SortTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: AppText.sans(size: 15)),
      trailing:
          selected ? const Icon(Icons.check, color: AppColors.primary) : null,
      onTap: onTap,
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? action;
  final VoidCallback onAction;

  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.onAction,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: AppText.sans(size: 24, weight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style:
                    AppText.sans(size: 13, color: AppColors.brown, height: 1.4),
              ),
            ],
          ),
        ),
        if (action != null)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action!,
                    style: AppText.sans(
                      size: 13,
                      weight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.arrow_forward,
                    size: 15,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.brown,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppText.sans(
                  size: 13,
                  weight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.brown,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, IconData) _artwork(Product product) {
  switch (product.name) {
    case 'Mug Dinoyo':
      return (const Color(0xFFE9D4C0), Icons.local_cafe_outlined);
    case 'Vas Meja':
      return (const Color(0xFFE7E1D7), Icons.yard_outlined);
    case 'Piring Saji':
      return (const Color(0xFFE8DCC9), Icons.dinner_dining_outlined);
    default:
      return (const Color(0xFFE5DDCF), Icons.spa_outlined);
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onTap;

  const _ProductCard({
    required this.product,
    required this.saved,
    required this.onSave,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final artwork = _artwork(product);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AssetPic(
                    product.image,
                    fallbackColor: artwork.$1,
                    fallbackIcon: artwork.$2,
                    fallbackIconSize: 54,
                    fallbackIconColor: AppColors.brown.withValues(alpha: 0.65),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _RatingBadge(rating: product.rating),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        product.category,
                        style: AppText.sans(
                          size: 10,
                          weight: FontWeight.w700,
                          color: AppColors.sageDark,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(size: 16, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.storefront_outlined,
                          size: 13,
                          color: AppColors.brown,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.shopName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                AppText.sans(size: 11, color: AppColors.brown),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Stok: ${product.stock}',
                      style: AppText.sans(size: 11, color: AppColors.brown),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatRupiah(product.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.sans(
                              size: 14,
                              weight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        InkResponse(
                          onTap: onSave,
                          radius: 20,
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Icon(
                              saved ? Icons.bookmark : Icons.bookmark_border,
                              size: 19,
                              color: AppColors.brown,
                            ),
                          ),
                        ),
                      ],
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

class _StudioCard extends StatelessWidget {
  final Studio studio;
  final VoidCallback onTap;

  const _StudioCard({required this.studio, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isWorkshop = studio.kind == StudioKind.workshop;
    final color =
        isWorkshop ? const Color(0xFFE8D8CA) : const Color(0xFFDDE5D4);
    final icon = isWorkshop ? Icons.person_outline : Icons.storefront_outlined;

    return SizedBox(
      width: 292,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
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
                    studio.image.isEmpty
                        ? Container(
                            color: color,
                            child: Icon(icon, size: 76, color: AppColors.brown),
                          )
                        : AssetPic(
                            studio.image,
                            fallbackColor: color,
                            fallbackIcon: icon,
                            fallbackIconSize: 76,
                          ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: _RatingBadge(rating: studio.rating),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studio.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(size: 17, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      studio.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(
                        size: 12,
                        color: AppColors.brown,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            studio.badge,
                            style: AppText.sans(
                              size: 11,
                              weight: FontWeight.w700,
                              color: AppColors.sageDark,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 17,
                          color: AppColors.brown,
                        ),
                      ],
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
}

class _RatingBadge extends StatelessWidget {
  final double rating;

  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    if (rating <= 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Belum diulas',
          style: AppText.sans(size: 10, weight: FontWeight.w700),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 14, color: AppColors.primary),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: AppText.sans(size: 11, weight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
