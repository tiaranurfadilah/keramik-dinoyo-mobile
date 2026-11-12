import 'package:flutter/material.dart';

import '../theme/kegiatan_theme.dart';

// Gambar dari aset atau internet. Kalau gagal dimuat, tampil kotak cadangan.
class ArtImage extends StatelessWidget {
  final String path;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;

  const ArtImage({
    super.key,
    required this.path,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
  });

  Widget _fallback() => Container(
        height: height,
        width: double.infinity,
        color: KColors.primarySoft,
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: KColors.primary, size: 34),
      );

  @override
  Widget build(BuildContext context) {
    final Widget image = path.startsWith('http')
        ? Image.network(path, height: height, width: double.infinity, fit: fit,
            errorBuilder: (context, error, stack) => _fallback())
        : Image.asset(path, height: height, width: double.infinity, fit: fit,
            errorBuilder: (context, error, stack) => _fallback());

    return ClipRRect(borderRadius: borderRadius, child: image);
  }
}

class KHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const KHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: KColors.text),
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: KColors.text),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color background;
  final Color color;
  final IconData? icon;
  final bool dot;
  final double fontSize;

  const Pill({
    super.key,
    required this.text,
    this.background = KColors.chip,
    this.color = KColors.text,
    this.icon,
    this.dot = false,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: KColors.primary, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
          ],
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}

class StarRow extends StatelessWidget {
  final double value;
  final double size;

  const StarRow({super.key, required this.value, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(i < value.round() ? Icons.star : Icons.star_border, size: size, color: KColors.primary),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const PrimaryButton({super.key, required this.label, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: KColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: KColors.line,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: Text(label)),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const SoftButton({super.key, required this.label, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: KColors.chip,
          foregroundColor: KColors.text,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(child: Text(label)),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: KColors.primary, letterSpacing: 0.8),
    );
  }
}

class Block extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;

  const Block({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color = KColors.surface,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}
