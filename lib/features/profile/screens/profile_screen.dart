import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/data/repositories/workshop_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/profile/viewmodels/profile_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/auth/screens/login_screen.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/ulasan_anda_screen.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/workshop_saya_screen.dart';
import 'pengaturan_akun_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileViewModel>(
      create: (ctx) => ProfileViewModel(
        auth: ctx.read<AuthRepository>(),
        workshops: ctx.read<WorkshopRepository>(),
      ),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Buka layar lain, lalu segarkan Profil saat kembali.
  Future<void> _open(BuildContext context, Widget page) async {
    final vm = context.read<ProfileViewModel>();

    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );

    vm.refresh();
  }

  Future<void> _logout(BuildContext context) async {
    String? errorMessage;
    try {
      await context.read<ProfileViewModel>().logout();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sesi di perangkat dihapus. $errorMessage')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profil',
              style: AppText.sans(size: 28, weight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            Center(
              child: Column(
                children: [
                  _ProfileAvatar(initial: vm.initial, size: 96),
                  const SizedBox(height: 16),
                  Text(
                    vm.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppText.sans(size: 24, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    vm.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppText.sans(size: 15, color: AppColors.brown),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const _SectionTitle('Aktivitas saya'),
            const SizedBox(height: 12),
            _ProfileActionCard(
              icon: Icons.handyman_outlined,
              iconColor: AppColors.sageDark,
              iconBackground: AppColors.sage,
              title: 'Workshop Saya',
              subtitle: vm.workshopSubtitle,
              badge: vm.workshopBadge,
              badgeColor: AppColors.sage,
              onTap: () => _open(context, const WorkshopSayaScreen()),
            ),
            const SizedBox(height: 10),
            _ProfileActionCard(
              icon: Icons.star,
              iconColor: AppColors.primary,
              iconBackground: AppColors.peach,
              title: 'Ulasan Saya',
              subtitle: vm.reviewSubtitle,
              badge: vm.reviewBadge,
              badgeColor: AppColors.field,
              onTap: () => _open(context, const UlasanAndaScreen()),
            ),
            const SizedBox(height: 26),
            const _SectionTitle('Pengaturan'),
            const SizedBox(height: 12),
            _ProfileActionCard(
              icon: Icons.manage_accounts_outlined,
              iconColor: AppColors.brown,
              iconBackground: const Color(0xFFE8E5E0),
              title: 'Pengaturan Akun',
              subtitle: 'Data diri, keamanan, dan privasi',
              onTap: () => _open(context, const PengaturanAkunScreen()),
            ),
            const SizedBox(height: 10),
            _ProfileActionCard(
              icon: Icons.help_outline,
              iconColor: AppColors.brown,
              iconBackground: const Color(0xFFE8E5E0),
              title: 'Bantuan',
              subtitle: 'Kontak pengrajin dan panduan',
              onTap: () => _toast(
                context,
                'Untuk bertanya tentang karya, buka detail produk lalu pilih Hubungi Pengrajin.',
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: TextButton.icon(
                onPressed: () => _logout(context),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFFCEAE5),
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.logout, size: 20),
                label: Text(
                  'Keluar akun',
                  style: AppText.sans(
                    size: 15,
                    weight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Column(
                children: [
                  Text(
                    'Kampung Keramik Dinoyo \u00B7 Versi 1.2.0',
                    textAlign: TextAlign.center,
                    style: AppText.sans(size: 12, color: AppColors.muted),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Lestarikan warisan tanah dan api',
                    style: AppText.sans(size: 13, color: AppColors.muted),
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

class _ProfileAvatar extends StatelessWidget {
  final String initial;
  final double size;

  const _ProfileAvatar({required this.initial, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.sage,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        initial,
        style: AppText.sans(
          size: size * 0.4,
          weight: FontWeight.w800,
          color: AppColors.sageDark,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppText.sans(size: 16, weight: FontWeight.w800),
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final String? badge;
  final Color badgeColor;
  final VoidCallback onTap;

  const _ProfileActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.badgeColor = AppColors.field,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 24, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.sans(size: 16, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppText.sans(size: 13, color: AppColors.brown),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    badge!,
                    style: AppText.sans(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.sageDark,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 23),
            ],
          ),
        ),
      ),
    );
  }
}
