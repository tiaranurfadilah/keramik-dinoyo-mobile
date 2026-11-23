import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

// Layar sementara untuk menu yang belum dibuat.
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(icon, size: 34, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: AppText.sans(size: 24, weight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: AppText.sans(
                  size: 15,
                  color: AppColors.brown,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
