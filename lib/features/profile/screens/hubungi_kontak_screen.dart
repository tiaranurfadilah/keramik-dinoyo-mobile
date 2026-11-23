import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/profile/viewmodels/contact_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';

class ArtisanContactScreen extends StatelessWidget {
  final Product product;

  const ArtisanContactScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ContactViewModel>(
      create: (ctx) => ContactViewModel(
        product: product,
        catalog: ctx.read<CatalogRepository>(),
      ),
      child: const _ContactView(),
    );
  }
}

class _ContactView extends StatelessWidget {
  const _ContactView();

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _copy(BuildContext context) async {
    await context.read<ContactViewModel>().copyMessage();

    if (!context.mounted) return;
    _snack(context, 'Template pesan berhasil disalin.');
  }

  Future<void> _continue(BuildContext context) async {
    final result = await context.read<ContactViewModel>().proceed();

    if (!context.mounted) return;

    if (result == ContactResult.noNumber) {
      _snack(context, 'Nomor kontak pengrajin belum diisi.');
    } else if (result == ContactResult.failed) {
      _snack(context, 'Tidak dapat membuka aplikasi kontak.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ContactViewModel>();
    final isWhatsapp = vm.method == ContactMethod.whatsapp;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Hubungi Pengrajin',
          style: AppText.sans(size: 20, weight: FontWeight.w700),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildArtisanCard(vm),
              const SizedBox(height: 24),
              Text(
                'Ada yang ingin ditanyakan?',
                style: AppText.sans(size: 24, weight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Tanyakan ketersediaan, konsultasi glasir, atau informasi karya keramik buatan tangan ini.',
                style: AppText.sans(
                    size: 15, color: AppColors.brown, height: 1.55),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pilih jalur komunikasi',
                      style: AppText.sans(size: 16, weight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    'Aktif 08.00\u201317.00',
                    style: AppText.sans(
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppColors.sageDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ContactOption(
                title: 'WhatsApp studio',
                subtitle: vm.whatsappSubtitle,
                icon: Icons.message_outlined,
                selected: isWhatsapp,
                onTap: () => vm.select(ContactMethod.whatsapp),
              ),
              const SizedBox(height: 10),
              _ContactOption(
                title: 'Panggilan langsung',
                subtitle: vm.phoneSubtitle,
                icon: Icons.call_outlined,
                selected: !isWhatsapp,
                onTap: () => vm.select(ContactMethod.phone),
              ),
              const SizedBox(height: 18),
              _buildMessageTemplate(context, vm),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Pengrajin biasanya membalas dalam waktu 15\u201330 menit pada jam operasional studio (08.00\u201317.00 WIB).',
                  style: AppText.sans(
                      size: 13, color: AppColors.brown, height: 1.5),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: vm.hasPhone ? () => _continue(context) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.border,
                    disabledForegroundColor: AppColors.muted,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  icon: Icon(isWhatsapp ? Icons.send_rounded : Icons.call,
                      size: 20),
                  label: Text(
                    isWhatsapp ? 'Lanjut ke WhatsApp' : 'Lakukan panggilan',
                    style: AppText.sans(
                      size: 16,
                      weight: FontWeight.w700,
                      color: vm.hasPhone ? Colors.white : AppColors.muted,
                    ),
                  ),
                ),
              ),
              if (!vm.hasPhone) ...[
                const SizedBox(height: 10),
                Text(
                  'Nomor kontak studio ini belum ditambahkan, jadi tombol belum bisa dipakai. Kamu tetap bisa menyalin template pesan di atas.',
                  style: AppText.sans(
                      size: 12, color: AppColors.muted, height: 1.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArtisanCard(ContactViewModel vm) {
    final product = vm.product;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(40),
            child: const AssetPic(
              'assets/images/pengrajin.jpg',
              width: 72,
              height: 72,
              fallbackColor: Color(0xFFE8D8CA),
              fallbackIcon: Icons.person_outline,
              fallbackIconSize: 42,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.studio.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sans(size: 17, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      product.rating > 0 ? Icons.star : Icons.info_outline,
                      size: 17,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.rating > 0
                          ? product.rating.toStringAsFixed(1)
                          : 'Belum diulas',
                      style: AppText.sans(size: 14, weight: FontWeight.w700),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      product.ratingCount > 0
                          ? '(${product.ratingCount} ulasan)'
                          : '',
                      style: AppText.sans(size: 12, color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Dinoyo, Kota Malang',
                  style: AppText.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageTemplate(BuildContext context, ContactViewModel vm) {
    final product = vm.product;

    return Container(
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
              Expanded(
                child: Text(
                  'Template pesan',
                  style: AppText.sans(size: 15, weight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: () => _copy(context),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                icon: const Icon(Icons.copy_outlined, size: 16),
                label: Text(
                  'Salin teks',
                  style: AppText.sans(
                    size: 12,
                    weight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AssetPic(
                    product.image,
                    width: 62,
                    height: 62,
                    fallbackColor: const Color(0xFFE9D4C0),
                    fallbackIcon: Icons.local_cafe_outlined,
                    fallbackIconSize: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Karya yang ditanyakan',
                        style: AppText.sans(size: 11, color: AppColors.brown),
                      ),
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(size: 14, weight: FontWeight.w800),
                      ),
                      Text(
                        formatRupiah(product.price),
                        style: AppText.sans(
                          size: 14,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '\u201C${vm.message}\u201D',
              style: AppText.sans(
                size: 14,
                color: AppColors.ink,
                height: 1.6,
                style: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ContactOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.field : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: selected ? AppColors.peach : AppColors.field,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: selected ? AppColors.primary : AppColors.brown,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.sans(size: 15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppText.sans(size: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? AppColors.primary : AppColors.border,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
