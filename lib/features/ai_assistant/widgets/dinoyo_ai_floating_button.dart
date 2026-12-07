
import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class DinoyoAiFloatingButton extends StatefulWidget {
  const DinoyoAiFloatingButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<DinoyoAiFloatingButton> createState() =>
      _DinoyoAiFloatingButtonState();
}

class _DinoyoAiFloatingButtonState extends State<DinoyoAiFloatingButton> {
  bool _showTip = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_showTip)
          Padding(
            padding: const EdgeInsets.only(bottom: 10, right: 2),
            child: Material(
              color: const Color(0xFF392B26),
              borderRadius: BorderRadius.circular(14),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 7, 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      color: AppColors.peach,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Butuh ide keramik atau informasi studio?',
                      style: AppText.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 24,
                        height: 24,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: 'Tutup pesan',
                      onPressed: () => setState(() => _showTip = false),
                      icon: const Icon(Icons.close, size: 15),
                      color: Colors.white70,
                    ),
                  ],
                ),
              ),
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              elevation: 3,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: widget.onPressed,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 8,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tanya AI',
                        style: AppText.sans(
                          size: 12,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(),
                  elevation: 6,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onPressed,
                    child: const SizedBox(
                      width: 58,
                      height: 58,
                      child: Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 17,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.sage,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '1',
                      style: AppText.sans(
                        size: 9,
                        weight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
