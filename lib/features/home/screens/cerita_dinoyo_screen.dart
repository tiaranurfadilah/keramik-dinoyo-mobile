import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/shared/widgets/common_widgets.dart';

class CeritaDinoyoScreen extends StatelessWidget {
  /// Dipanggil saat tombol "Lihat kegiatan" ditekan (pindah ke tab Kegiatan).
  final VoidCallback onSeeActivities;

  const CeritaDinoyoScreen({super.key, required this.onSeeActivities});

  // Teks draf. Ganti dengan cerita asli dari pengrajin Dinoyo.
  static const String _title =
      'Dari tanah liat hingga menjadi identitas Dinoyo';
  static const List<String> _paragraphs = [
    'Kampung Keramik Dinoyo di Malang dikenal sebagai sentra kriya keramik yang tumbuh dari tangan para pengrajinnya.',
    'Di sini tanah liat diolah menjadi berbagai karya keramik, lalu keterampilannya diwariskan dari satu generasi ke generasi berikutnya.',
    'Tradisi ini telah berlangsung lebih dari setengah abad. Kini pengunjung bisa belajar langsung lewat lokakarya dan berkenalan dengan para pengrajin.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: AppColors.ink),
                  ),
                  Text(
                    'Cerita Dinoyo',
                    style: AppText.sans(size: 20, weight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: const SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: AssetPic('assets/images/home2.png'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _title,
                    style: AppText.sans(
                      size: 24,
                      weight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final p in _paragraphs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        p,
                        style: AppText.sans(
                          size: 15,
                          color: AppColors.brown,
                          height: 1.6,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: 'Lihat kegiatan',
                    showArrow: true,
                    height: 48,
                    fontSize: 15,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onSeeActivities();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
