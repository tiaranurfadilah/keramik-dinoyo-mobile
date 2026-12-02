
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/viewmodels/review_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/widgets/workshop_widgets.dart';
import 'beri_ulasan_screen.dart';

class UlasanAndaScreen extends StatefulWidget {
  const UlasanAndaScreen({super.key});

  @override
  State<UlasanAndaScreen> createState() => _UlasanAndaScreenState();
}

class _UlasanAndaScreenState extends State<UlasanAndaScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ReviewViewModel>().fetchPublicReviews();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewViewModel>();
    final List<Review> reviews = vm.reviews;

    return Scaffold(
      backgroundColor: AppColors.workshopBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const BeriUlasanScreen(),
          ),
        ),
        backgroundColor: AppColors.workshopPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Tulis Ulasan'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const KHeader(title: 'Ulasan Pengunjung'),
            Expanded(
              child: vm.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : vm.error.isNotEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  vm.error,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: vm.fetchPublicReviews,
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : reviews.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.rate_review_outlined,
                                      size: 48,
                                      color: AppColors.workshopMuted,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Belum ada ulasan',
                                      style: AppText.sans(
                                        size: 18,
                                        weight: FontWeight.w800,
                                        color: AppColors.workshopText,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Jadilah pengunjung pertama yang berbagi pengalaman!',
                                      textAlign: TextAlign.center,
                                      style: AppText.sans(
                                        size: 14,
                                        color: AppColors.workshopMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: vm.fetchPublicReviews,
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  20, 4, 20, 96,
                                ),
                                itemCount: reviews.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) =>
                                    _ReviewCard(review: reviews[index]),
                              ),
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
            review.userName.isNotEmpty
                ? review.userName
                : 'Pengunjung Kampung Keramik',
            style: AppText.sans(
              size: 16,
              weight: FontWeight.w800,
              color: AppColors.workshopText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            review.target,
            style: AppText.sans(
              size: 13,
              color: AppColors.workshopMuted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StarRow(value: review.rating.toDouble(), size: 20),
              Text(
                tanggalLengkap(review.createdAt),
                style: AppText.sans(
                  size: 13,
                  color: AppColors.workshopMuted,
                ),
              ),
            ],
          ),
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in review.tags)
                  Pill(text: tag, fontSize: 12),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            review.text,
            style: AppText.sans(
              size: 15,
              color: AppColors.workshopMuted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
