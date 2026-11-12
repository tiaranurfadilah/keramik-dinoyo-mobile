import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Tombol kembali untuk layar tab: membawa pengguna ke tab Home.
class TabBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const TabBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Kembali',
      child: Material(
        color: AppColors.field,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(Icons.arrow_back, size: 20, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
