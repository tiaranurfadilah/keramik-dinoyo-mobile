import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/core/utils/validators.dart';
import 'package:keramik_dinoyo_mobile/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/app_text_field.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/app/presentation/screens/main_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final error = await context.read<AuthViewModel>().register(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
          phone: _phoneCtrl.text,
        );

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Akun berhasil dibuat.')));

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthViewModel>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                alignment: Alignment.centerLeft,
                icon: const Icon(Icons.arrow_back, color: AppColors.ink),
              ),
              const SizedBox(height: 6),
              Text(
                'Buat akun',
                style: AppText.sans(
                  size: 28,
                  weight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Isi data berikut untuk mulai memakai aplikasi.',
                style: AppText.sans(size: 14, color: AppColors.brown),
              ),
              const SizedBox(height: 18),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Nama lengkap',
                      hint: 'Nama kamu',
                      icon: Icons.person_outline,
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Nama lengkap'),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Alamat email',
                      hint: 'nama@email.com',
                      icon: Icons.mail_outline,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Nomor WhatsApp',
                      hint: '08123456789',
                      icon: Icons.phone_outlined,
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Nomor WhatsApp belum dapat disimpan saat pendaftaran.',
                        style: AppText.sans(size: 11, color: AppColors.muted),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Kata sandi',
                      hint: 'Minimal 8 karakter',
                      icon: Icons.lock_outline,
                      controller: _passCtrl,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Ulangi kata sandi',
                      hint: 'Ketik ulang kata sandi',
                      icon: Icons.lock_reset_outlined,
                      controller: _confirmCtrl,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: Validators.confirm(() => _passCtrl.text),
                    ),
                    const SizedBox(height: 14),
                    FormField<bool>(
                      initialValue: false,
                      validator: (v) => v == true
                          ? null
                          : 'Centang persetujuan untuk melanjutkan.',
                      builder: (state) {
                        final checked = state.value ?? false;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => state.didChange(!checked),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: checked
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: AppColors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    child: checked
                                        ? const Icon(
                                            Icons.check,
                                            size: 15,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Saya setuju dengan ketentuan penggunaan aplikasi.',
                                      style: AppText.sans(
                                        size: 13,
                                        color: AppColors.brown,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (state.hasError)
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 6, left: 34),
                                child: Text(
                                  state.errorText!,
                                  style: AppText.sans(
                                    size: 12,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: isLoading ? 'Mendaftarkan...' : 'Daftar',
                isLoading: isLoading,
                onPressed: isLoading ? null : _submit,
              ),
              const SizedBox(height: 14),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      'Sudah punya akun? ',
                      style: AppText.sans(size: 14, color: AppColors.brown),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        'Masuk',
                        style: AppText.sans(
                          size: 14,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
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
