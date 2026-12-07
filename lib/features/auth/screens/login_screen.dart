import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/core/utils/validators.dart';
import 'package:keramik_dinoyo_mobile/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/app_text_field.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';
import 'package:keramik_dinoyo_mobile/app/presentation/screens/main_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<AuthViewModel>();
    final ok = await vm.login(_emailCtrl.text.trim(), _passCtrl.text);

    if (!mounted) return;

    if (!ok) {
      _message(vm.error ?? 'Gagal masuk. Coba lagi.');
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthViewModel>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const LogoMark(size: 76),
                    const SizedBox(height: 16),
                    Text(
                      'Selamat datang',
                      textAlign: TextAlign.center,
                      style: AppText.sans(
                        size: 28,
                        weight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Masuk untuk melihat studio, lokakarya, dan karya keramik Dinoyo.',
                      textAlign: TextAlign.center,
                      style: AppText.sans(
                        size: 14,
                        color: AppColors.brown,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            AppTextField(
                              label: 'Alamat email',
                              hint: 'nama@email.com',
                              icon: Icons.mail_outline,
                              controller: _emailCtrl,
                              fillColor: AppColors.background,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: Validators.email,
                            ),
                            const SizedBox(height: 14),
                            AppTextField(
                              label: 'Kata sandi',
                              hint: 'Masukkan kata sandi',
                              icon: Icons.lock_outline,
                              controller: _passCtrl,
                              fillColor: AppColors.background,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              validator: Validators.password,
                            ),
                            const SizedBox(height: 20),
                            PrimaryButton(
                              label: isLoading ? 'Menghubungkan...' : 'Masuk',
                              showArrow: !isLoading,
                              height: 48,
                              fontSize: 15,
                              isLoading: isLoading,
                              onPressed: isLoading ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        Text(
                          'Belum punya akun? ',
                          style: AppText.sans(
                            size: 14,
                            color: AppColors.brown,
                          ),
                        ),
                        GestureDetector(
                          onTap: _openRegister,
                          child: Text(
                            'Daftar sekarang',
                            style: AppText.sans(
                              size: 14,
                              weight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
