import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

// Isian teks dengan label huruf biasa, dipakai di login dan daftar.
class AppTextField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final Color? fillColor;

  const AppTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.fillColor,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppText.sans(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          validator: widget.validator,
          style: AppText.sans(size: 15, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppText.sans(
              size: 15,
              color: AppColors.brown.withValues(alpha: 0.55),
            ),
            prefixIcon: Icon(widget.icon, size: 20, color: AppColors.brown),
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.brown,
                    ),
                  )
                : null,
            filled: true,
            fillColor: widget.fillColor ?? AppColors.field,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: border(Colors.transparent, 0),
            enabledBorder: border(Colors.transparent, 0),
            focusedBorder: border(AppColors.primary, 1.5),
            errorBorder: border(AppColors.error, 1),
            focusedErrorBorder: border(AppColors.error, 1.5),
            errorStyle: AppText.sans(size: 12, color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
