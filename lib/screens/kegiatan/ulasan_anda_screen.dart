import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/workshop.dart';
import '../../theme/kegiatan_theme.dart';
import '../../utils/formatters.dart';
import '../../viewmodels/review_viewmodel.dart';
import '../../widgets/kegiatan_widgets.dart';
import 'beri_ulasan_screen.dart';

class UlasanAndaScreen extends StatelessWidget {
  const UlasanAndaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Daftar ikut berubah sendiri setiap ada ulasan baru.
    final List<Review> reviews = context.watch<ReviewViewModel>().reviews;

    return Scaffold(
      backgroundColor: KColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const BeriUlasanScreen()),
        ),
        backgroundColor: KColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Tulis Ulasan'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const KHeader(title: 'Ulasan Anda'),
            Expanded(
              child: reviews.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.rate_review_outlined,
                              size: 48,
                              color: KColors.muted,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada ulasan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: KColors.text,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Ulasan yang kamu kirim akan muncul di sini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: KColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: reviews.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) =>
                          _ReviewCard(review: reviews[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Block(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            review.target,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: KColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              StarRow(value: review.rating.toDouble(), size: 20),
              const SizedBox(width: 10),
              Text(
                tanggalLengkap(review.createdAt),
                style: const TextStyle(fontSize: 13, color: KColors.muted),
              ),
            ],
          ),
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final t in review.tags) Pill(text: t, fontSize: 12)],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            review.text,
            style: const TextStyle(
              fontSize: 15,
              color: KColors.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
