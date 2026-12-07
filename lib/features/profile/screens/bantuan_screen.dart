import 'package:flutter/material.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  static const _questions = [
    (
      question: 'Bagaimana cara menghubungi pengrajin?',
      answer:
          'Buka detail produk yang kamu minati, lalu pilih Hubungi Pengrajin. Menu itu untuk pertanyaan tentang produk; kontak bantuan aplikasi belum tersedia.',
    ),
    (
      question: 'Bagaimana cara mendaftar lokakarya?',
      answer:
          'Buka tab Kegiatan, pilih lokakarya, lalu isi formulir pendaftaran. Pendaftaran melalui aplikasi belum tersedia karena belum didukung backend. Pastikan jadwal, biaya, dan ketersediaan dengan pengrajin.',
    ),
    (
      question: 'Di mana saya bisa melihat ulasan?',
      answer:
          'Buka Profil lalu pilih Ulasan Saya untuk melihat daftar ulasan pengunjung. Daftar ini menampilkan ulasan publik, bukan hanya ulasan dari akunmu.',
    ),
    (
      question: 'Apakah perubahan profil langsung tersimpan?',
      answer:
          'Formulir pengubahan profil dapat digunakan, tetapi perubahan data dan foto saat ini belum tersimpan permanen ke backend. Foto yang dipilih juga hanya tersedia sementara di aplikasi.',
    ),
    (
      question: 'Apakah kata sandi akun benar-benar berubah?',
      answer:
          'Halaman ubah kata sandi saat ini hanya memeriksa isian formulir. Perubahan kata sandi belum terhubung ke backend, jadi kata sandi akun belum benar-benar berubah.',
    ),
    (
      question: 'Apakah pengaturan notifikasi sudah aktif?',
      answer:
          'Sakelar notifikasi saat ini hanya mengubah tampilannya sementara. Notifikasi perangkat belum diatur dan pilihan ini tidak tersimpan setelah aplikasi ditutup.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Bantuan',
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.support_agent_outlined,
                    color: AppColors.sageDark,
                    size: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ada yang bisa dibantu?',
                          style: AppText.sans(
                            size: 17,
                            weight: FontWeight.w800,
                            color: AppColors.sageDark,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Temukan jawaban untuk penggunaan fitur aplikasi.',
                          style: AppText.sans(
                            size: 14,
                            color: AppColors.sageDark,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Pertanyaan yang sering ditanyakan',
              style: AppText.sans(size: 18, weight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final item in _questions) ...[
              _HelpQuestion(
                question: item.question,
                answer: item.answer,
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Butuh bantuan lebih lanjut?',
                    style: AppText.sans(size: 16, weight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kontak bantuan aplikasi belum tersedia. Untuk pertanyaan tentang karya, hubungi pengrajin melalui halaman detail produk.',
                    style: AppText.sans(
                      size: 14,
                      color: AppColors.brown,
                      height: 1.5,
                    ),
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

class _HelpQuestion extends StatelessWidget {
  const _HelpQuestion({
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.muted,
        title: Text(
          question,
          style: AppText.sans(size: 14, weight: FontWeight.w700),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: AppText.sans(
                size: 14,
                color: AppColors.brown,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
