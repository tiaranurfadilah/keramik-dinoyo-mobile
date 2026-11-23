import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/home/viewmodels/cari_keramik_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/screens/product/product_detail_screen.dart';

class CariKeramikSheet extends StatelessWidget {
  const CariKeramikSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CariKeramikViewModel>(
      create: (ctx) => CariKeramikViewModel(ctx.read<CatalogRepository>()),
      child: const _SheetBody(),
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody();

  void _open(BuildContext context, Product product) {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CariKeramikViewModel>();
    final results = vm.results;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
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
              'Cari keramik',
              style: AppText.sans(size: 22, weight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih kategori dan anggaran, lalu lihat karya yang cocok.',
              style: AppText.sans(size: 14, color: AppColors.brown),
            ),
            const SizedBox(height: 16),
            Text(
              'Kategori',
              style: AppText.sans(size: 13, weight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: vm.category == null,
                  onTap: () => vm.selectCategory(null),
                ),
                for (final c in vm.categories)
                  _FilterChip(
                    label: c,
                    selected: vm.category == c,
                    onTap: () => vm.selectCategory(c),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Anggaran',
              style: AppText.sans(size: 13, weight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0;
                    i < CariKeramikViewModel.budgetLabels.length;
                    i++)
                  _FilterChip(
                    label: CariKeramikViewModel.budgetLabels[i],
                    selected: vm.budget == i,
                    onTap: () => vm.selectBudget(i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${results.length} karya ditemukan dari maksimal 100 hasil kategori',
              style: AppText.sans(size: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: vm.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : vm.error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                vm.error!,
                                textAlign: TextAlign.center,
                                style: AppText.sans(
                                  size: 14,
                                  color: AppColors.brown,
                                ),
                              ),
                              TextButton(
                                onPressed: vm.load,
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        )
                      : results.isEmpty
                          ? Center(
                              child: Text(
                                'Belum ada karya yang cocok. Coba ubah pilihan.',
                                textAlign: TextAlign.center,
                                style: AppText.sans(
                                    size: 14, color: AppColors.brown),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.only(bottom: 24),
                              itemCount: results.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                final p = results[i];

                                return Material(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => _open(context, p),
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: SizedBox(
                                              width: 64,
                                              height: 64,
                                              child: AssetPic(p.image),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  p.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppText.sans(
                                                    size: 15,
                                                    weight: FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  p.category,
                                                  style: AppText.sans(
                                                    size: 12,
                                                    color: AppColors.muted,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  formatRupiah(p.price),
                                                  style: AppText.sans(
                                                    size: 14,
                                                    weight: FontWeight.w800,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: AppColors.brown,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.field,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppText.sans(
            size: 13,
            weight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
