import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/viewmodels/detail_workshop_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/screens/daftar_workshop_screen.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/widgets/workshop_widgets.dart';

class DetailWorkshopScreen extends StatelessWidget {
  final Workshop workshop;

  const DetailWorkshopScreen({super.key, required this.workshop});

  @override
  Widget build(BuildContext context) {
    return Provider<DetailWorkshopViewModel>(
      create: (_) => DetailWorkshopViewModel(workshop),
      child: const _DetailView(),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  Future<void> _openMap(BuildContext context) async {
    final ok = await context.read<DetailWorkshopViewModel>().openMap();

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
      );
    }
  }

  Future<void> _openRegistrationForm(
    BuildContext context,
    Workshop workshop,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DaftarWorkshopScreen(workshop: workshop),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DetailWorkshopViewModel>();
    final w = vm.workshop;

    return Scaffold(
      backgroundColor: AppColors.workshopBackground,
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12 + MediaQuery.of(context).padding.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.workshopBorder)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final price = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Biaya Pelatihan',
                  style: AppText.sans(
                    size: 13,
                    color: AppColors.workshopMuted,
                  ),
                ),
                Text(
                  vm.priceText,
                  style: AppText.sans(
                    size: 22,
                    weight: FontWeight.w800,
                    color: AppColors.workshopPrimary,
                  ),
                ),
                Text(
                  'per orang',
                  style: AppText.sans(
                    size: 13,
                    color: AppColors.workshopMuted,
                  ),
                ),
              ],
            );
            final action = PrimaryButton(
              label: 'Form Pendaftaran',
              icon: Icons.calendar_today_outlined,
              onPressed: () => _openRegistrationForm(context, w),
            );

            if (constraints.maxWidth < 380) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  price,
                  const SizedBox(height: 10),
                  action,
                ],
              );
            }

            return Row(
              children: [
                Expanded(flex: 4, child: price),
                const SizedBox(width: 12),
                Expanded(flex: 5, child: action),
              ],
            );
          },
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const KHeader(title: 'Detail Workshop'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  _Hero(workshop: w),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.brush_outlined,
                          size: 16, color: AppColors.workshopMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          w.area,
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.workshopMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    w.title,
                    style: AppText.sans(
                      size: 30,
                      weight: FontWeight.w800,
                      color: AppColors.workshopText,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Pill(
                        text: vm.ratingText,
                        icon: Icons.star,
                        color: AppColors.workshopText,
                        background: AppColors.workshopSurface,
                        fontSize: 14,
                      ),
                      Pill(
                        text: w.duration,
                        icon: Icons.schedule,
                        background: AppColors.workshopSurface,
                        fontSize: 14,
                      ),
                      Pill(
                        text: '${vm.priceText} /orang',
                        icon: Icons.local_offer_outlined,
                        background: AppColors.successSoft,
                        color: AppColors.success,
                        fontSize: 14,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const SectionLabel('TENTANG PENGALAMAN'),
                  const SizedBox(height: 8),
                  Text(
                    w.headline,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.workshopText,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    w.about,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.workshopMuted,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _Benefits(items: w.benefits),
                  const SizedBox(height: 24),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Instruktur & Studio',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.workshopText,
                        ),
                      ),
                      SectionLabel('DATA WORKSHOP'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InstructorCard(workshop: w),
                  const SizedBox(height: 12),
                  _StudioInfo(vm: vm),
                  const SizedBox(height: 24),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jadwal Workshop',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.workshopText,
                        ),
                      ),
                      SectionLabel('JADWAL BACKEND'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final s in w.sessions)
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.workshopSurface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.label,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.workshopPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.time,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.workshopText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.left,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.workshopMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () => _openMap(context),
                    child: Block(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.explore_outlined,
                                      color: AppColors.workshopPrimary),
                                  SizedBox(width: 8),
                                  Text(
                                    'Peta Lokasi Studio',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.workshopText,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                w.mapNote,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.workshopMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (w.mapImage.isEmpty)
                            Container(
                              height: 150,
                              decoration: BoxDecoration(
                                color: AppColors.workshopPrimarySoft,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 34,
                                      color: AppColors.workshopPrimary,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Pratinjau peta belum tersedia',
                                      style: AppText.sans(
                                        size: 14,
                                        weight: FontWeight.w700,
                                        color: AppColors.workshopPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            ArtImage(
                              path: w.mapImage,
                              height: 150,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          const SizedBox(height: 10),
                          const Text(
                            'Ketuk untuk membuka di Google Maps',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.workshopPrimary,
                            ),
                          ),
                        ],
                      ),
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

class _Hero extends StatelessWidget {
  final Workshop workshop;

  const _Hero({required this.workshop});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ArtImage(
          path: workshop.image,
          height: 250,
          borderRadius: BorderRadius.circular(24),
        ),
        const Positioned(
          left: 14,
          top: 14,
          child: Pill(
            text: 'PENGALAMAN KRIYA',
            background: Colors.white,
            color: AppColors.workshopPrimary,
            dot: true,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 28, 14, 12),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0xB3000000)],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_done_outlined,
                    color: Colors.white, size: 16),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Informasi workshop dari backend',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  workshop.slotNote,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Benefits extends StatelessWidget {
  final List<Benefit> items;

  const _Benefits({required this.items});

  @override
  Widget build(BuildContext context) {
    return Block(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Yang kamu dapat',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.workshopText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            items.isEmpty
                ? 'Informasi fasilitas belum tersedia dari backend.'
                : 'Informasi fasilitas workshop',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.workshopMuted,
            ),
          ),
          const SizedBox(height: 16),
          for (final b in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: AppColors.successSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check,
                        size: 18, color: AppColors.success),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.workshopText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          b.text,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.workshopMuted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InstructorCard extends StatelessWidget {
  final Workshop workshop;

  const _InstructorCard({required this.workshop});

  @override
  Widget build(BuildContext context) {
    return Block(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.workshopPrimarySoft,
            child:
                Icon(Icons.person, color: AppColors.workshopPrimary, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      workshop.instructor,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.workshopText,
                      ),
                    ),
                    Pill(
                      text: workshop.instructorRole,
                      background: AppColors.workshopPrimarySoft,
                      color: AppColors.workshopPrimary,
                      fontSize: 11,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  workshop.instructorBio,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.workshopMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioInfo extends StatelessWidget {
  final DetailWorkshopViewModel vm;

  const _StudioInfo({required this.vm});

  Widget _row(IconData icon, String title, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.workshopChip,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppColors.workshopMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.workshopText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.workshopMuted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = vm.workshop;

    return Block(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 2),
      child: Column(
        children: [
          _row(Icons.location_on_outlined, w.studio, w.address),
          _row(
            Icons.event_note_outlined,
            'Jadwal Sesi Fleksibel',
            'Pilihan: ${vm.sessionTimes}',
          ),
          _row(
            Icons.groups_outlined,
            'Kapasitas Intim & Nyaman',
            vm.capacityText,
          ),
          _row(
            Icons.handyman_outlined,
            'Perlengkapan Disediakan',
            'Termasuk celemek kerja, spon, air, alat pemotong, serta sabun cuci tangan.',
          ),
        ],
      ),
    );
  }
}
