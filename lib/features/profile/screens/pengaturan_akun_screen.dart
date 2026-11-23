import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/profile/viewmodels/account_settings_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/auth/screens/login_screen.dart';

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

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _editProfile(BuildContext context) async {
    _snack(context, 'Backend belum menyediakan endpoint untuk mengubah profil.');
  }

  void _showPasswordInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(
          'Ubah kata sandi',
          style: AppText.sans(size: 20, weight: FontWeight.w800),
        ),
        content: Text(
          'Penggantian kata sandi akan tersedia setelah akun tersambung ke server.',
          style: AppText.sans(size: 14, color: AppColors.brown, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Mengerti',
              style: AppText.sans(
                size: 14,
                weight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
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
            child: Text(
              vm.initial,
              style: AppText.sans(
                size: 40,
                weight: FontWeight.w800,
                color: AppColors.sageDark,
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
              onPressed: () => _snack(
                context,
                'Backend belum menyediakan endpoint untuk mengubah profil.',
              ),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFE8E5E0),
                foregroundColor: AppColors.ink,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              label: Text(
                'Edit profil belum tersedia',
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
            subtitle: 'Nama, email, nomor WhatsApp',
            onTap: () => _editProfile(context),
          ),
          const _Divider(),
          _Option(
            icon: Icons.lock_outline,
            title: 'Ubah kata sandi',
            subtitle: 'Perbarui kata sandi akun',
            onTap: () => _showPasswordInfo(context),
          ),
          const _Divider(),
          _Option(
            icon: Icons.notifications_none,
            title: 'Notifikasi',
            subtitle: 'Pemberitahuan workshop dan aktivitas',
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

class _ProfileDraft {
  final String name;
  final String email;
  final String phone;

  const _ProfileDraft(this.name, this.email, this.phone);
}

// Dialog memegang kontrolernya sendiri, jadi aman saat animasi tutup berjalan.
class _EditProfileDialog extends StatefulWidget {
  final AccountSettingsViewModel vm;

  const _EditProfileDialog({required this.vm});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.vm.rawName);
  late final _emailCtrl = TextEditingController(text: widget.vm.rawEmail);
  late final _phoneCtrl = TextEditingController(text: widget.vm.rawPhone);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      _ProfileDraft(_nameCtrl.text, _emailCtrl.text, _phoneCtrl.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        'Informasi pribadi',
        style: AppText.sans(size: 20, weight: FontWeight.w800),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Field(
                controller: _nameCtrl,
                label: 'Nama',
                keyboardType: TextInputType.name,
                validator: widget.vm.validateName,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _emailCtrl,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: widget.vm.validateEmail,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _phoneCtrl,
                label: 'Nomor WhatsApp',
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Batal',
            style: AppText.sans(size: 14, color: AppColors.brown),
          ),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(
            'Simpan',
            style: AppText.sans(
              size: 14,
              weight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: AppText.sans(size: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppText.sans(size: 13, color: AppColors.brown),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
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
