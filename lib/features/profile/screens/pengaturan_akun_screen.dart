import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/profile/viewmodels/account_settings_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/auth/screens/login_screen.dart';
import 'edit_profil_screen.dart';
import 'ubah_kata_sandi_screen.dart';

class PengaturanAkunScreen extends StatelessWidget {
  const PengaturanAkunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AccountSettingsViewModel>(
      create: (ctx) => AccountSettingsViewModel(ctx.read<AuthRepository>()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  void _editProfile(
    BuildContext context,
    AccountSettingsViewModel viewModel,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditProfilScreen(viewModel: viewModel),
      ),
    );
  }

  void _openPasswordScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const UbahKataSandiScreen(),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    String? errorMessage;
    try {
      await context.read<AccountSettingsViewModel>().logout();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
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
    final vm = context.watch<AccountSettingsViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Pengaturan Akun',
          style: AppText.sans(size: 20, weight: FontWeight.w700),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: AppColors.brown),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileCard(context, vm),
                      const SizedBox(height: 26),
                      Text(
                        'Akun',
                        style: AppText.sans(size: 16, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      _buildOptions(context, vm),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: TextButton.icon(
                  onPressed: () => _logout(context),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFFFDCD7),
                    foregroundColor: AppColors.primary,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.logout, size: 20),
                  label: Text(
                    'Keluar dari akun',
                    style: AppText.sans(
                      size: 15,
                      weight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Kampung Keramik Dinoyo \u00B7 v1.2.0',
                style: AppText.sans(size: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AccountSettingsViewModel vm) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sage,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.background, width: 5),
            ),
            child: vm.profilePhoto == null
                ? Text(
                    vm.initial,
                    style: AppText.sans(
                      size: 40,
                      weight: FontWeight.w800,
                      color: AppColors.sageDark,
                    ),
                  )
                : ClipOval(
                    child: Image.memory(
                      vm.profilePhoto!,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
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
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: TextButton.icon(
              onPressed: () => _editProfile(context, vm),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFE8E5E0),
                foregroundColor: AppColors.ink,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              label: Text(
                'Edit Profil',
                style: AppText.sans(size: 15, weight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptions(BuildContext context, AccountSettingsViewModel vm) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          _Option(
            icon: Icons.person_outline,
            title: 'Informasi pribadi',
            subtitle: 'Nama, alamat email, nomor WhatsApp',
            onTap: () => _editProfile(context, vm),
          ),
          const _Divider(),
          _Option(
            icon: Icons.lock_outline,
            title: 'Ubah kata sandi',
            subtitle: 'Perbarui kata sandi akun',
            onTap: () => _openPasswordScreen(context),
          ),
          const _Divider(),
          _Option(
            icon: Icons.notifications_none,
            title: 'Notifikasi',
            subtitle: 'Pemberitahuan lokakarya dan aktivitas',
            trailing: Switch.adaptive(
              value: vm.notificationsEnabled,
              activeThumbColor: AppColors.primary,
              onChanged: vm.setNotifications,
            ),
            onTap: () => vm.setNotifications(!vm.notificationsEnabled),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _Option({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: AppColors.field,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: AppColors.primary),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(size: 13, color: AppColors.brown),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  const Icon(
                    Icons.chevron_right,
                    size: 24,
                    color: AppColors.muted,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 70),
      child: Divider(height: 1, color: AppColors.border),
    );
  }
}
