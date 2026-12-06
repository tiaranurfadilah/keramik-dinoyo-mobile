import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class UbahKataSandiScreen extends StatefulWidget {
  const UbahKataSandiScreen({super.key});

  @override
  State<UbahKataSandiScreen> createState() => _UbahKataSandiScreenState();
}

class _UbahKataSandiScreenState extends State<UbahKataSandiScreen> {
  static const _background = Color(0xFFF7F1E8);
  static const _terracotta = Color(0xFFA65D43);
  static const _darkBrown = Color(0xFF3E3028);

  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmation = true;
  bool _isCompleted = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  String? _validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi saat ini wajib diisi.';
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi baru wajib diisi.';
    }
    if (value.length < 8) return 'Kata sandi minimal 8 karakter.';
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$').hasMatch(value)) {
      return 'Gunakan kombinasi huruf dan angka.';
    }
    if (value == _currentPasswordController.text) {
      return 'Kata sandi baru harus berbeda dari kata sandi saat ini.';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi.';
    }
    if (value != _newPasswordController.text) {
      return 'Konfirmasi kata sandi tidak sama.';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isCompleted = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Ubah Kata Sandi',
          style: AppText.sans(
            size: 20,
            weight: FontWeight.w700,
            color: _darkBrown,
          ),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: _darkBrown),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _isCompleted ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  _buildIntroduction(),
                  const SizedBox(height: 18),
                  _buildPasswordFields(),
                  const SizedBox(height: 14),
                  _buildRequirements(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _terracotta,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  'Simpan Kata Sandi',
                  style: AppText.sans(
                    size: 15,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroduction() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFFF2E5D7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline,
              color: _terracotta,
              size: 36,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Jaga keamanan akunmu',
            textAlign: TextAlign.center,
            style: AppText.sans(
              size: 19,
              weight: FontWeight.w800,
              color: _darkBrown,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Buat kata sandi baru agar akunmu tetap aman.',
            textAlign: TextAlign.center,
            style: AppText.sans(
              size: 13,
              color: _darkBrown,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          _PasswordField(
            label: 'Kata Sandi Saat Ini',
            hint: 'Masukkan kata sandi saat ini',
            controller: _currentPasswordController,
            obscureText: _obscureCurrentPassword,
            validator: _validateCurrentPassword,
            onVisibilityPressed: () => setState(
              () => _obscureCurrentPassword = !_obscureCurrentPassword,
            ),
          ),
          const SizedBox(height: 14),
          _PasswordField(
            label: 'Kata Sandi Baru',
            hint: 'Masukkan kata sandi baru',
            controller: _newPasswordController,
            obscureText: _obscureNewPassword,
            validator: _validateNewPassword,
            onVisibilityPressed: () => setState(
              () => _obscureNewPassword = !_obscureNewPassword,
            ),
          ),
          const SizedBox(height: 14),
          _PasswordField(
            label: 'Konfirmasi Kata Sandi Baru',
            hint: 'Masukkan ulang kata sandi baru',
            controller: _confirmationController,
            obscureText: _obscureConfirmation,
            validator: _validateConfirmation,
            onVisibilityPressed: () => setState(
              () => _obscureConfirmation = !_obscureConfirmation,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirements() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2E5D7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ketentuan kata sandi',
            style: AppText.sans(
              size: 13,
              weight: FontWeight.w700,
              color: _darkBrown,
            ),
          ),
          const SizedBox(height: 8),
          const _RequirementText('Minimal 8 karakter.'),
          const _RequirementText('Gunakan kombinasi huruf dan angka.'),
          const _RequirementText(
            'Kata sandi baru harus berbeda dari kata sandi lama.',
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(
              color: Color(0xFFE7EFDf),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: _terracotta,
              size: 48,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Kata Sandi Berhasil Diubah!',
            textAlign: TextAlign.center,
            style: AppText.sans(
              size: 22,
              weight: FontWeight.w800,
              color: _darkBrown,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Kata sandi akunmu telah diperbarui.',
            textAlign: TextAlign.center,
            style: AppText.sans(size: 14, color: _darkBrown, height: 1.5),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: _terracotta,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                'Kembali ke Pengaturan',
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
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.obscureText,
    required this.validator,
    required this.onVisibilityPressed,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final String? Function(String?) validator;
  final VoidCallback onVisibilityPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7, left: 2),
          child: Text(
            label,
            style: AppText.sans(
              size: 13,
              weight: FontWeight.w600,
              color: _UbahKataSandiScreenState._darkBrown,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          validator: validator,
          style: AppText.sans(
            size: 15,
            weight: FontWeight.w600,
            color: _UbahKataSandiScreenState._darkBrown,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.sans(
              size: 13,
              color: AppColors.muted,
            ),
            filled: true,
            fillColor: const Color(0xFFFCFAF7),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            suffixIcon: IconButton(
              tooltip: obscureText ? 'Tampilkan $label' : 'Sembunyikan $label',
              onPressed: onVisibilityPressed,
              icon: Icon(
                obscureText
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.muted,
                size: 20,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE9E1D8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE9E1D8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: _UbahKataSandiScreenState._terracotta,
              ),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

class _RequirementText extends StatelessWidget {
  const _RequirementText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle,
              size: 6, color: _UbahKataSandiScreenState._terracotta),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppText.sans(
                size: 12,
                color: _UbahKataSandiScreenState._darkBrown,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
