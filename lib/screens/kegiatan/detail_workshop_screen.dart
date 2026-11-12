import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/workshop.dart';
import '../../theme/kegiatan_theme.dart';
import '../../viewmodels/detail_workshop_viewmodel.dart';
import '../../widgets/kegiatan_widgets.dart';
import 'daftar_workshop_screen.dart';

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

  Future<void> _register(BuildContext context, Workshop w) async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => DaftarWorkshopScreen(workshop: w)),
    );

    if (done == true && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _openMap(BuildContext context) async {
    final ok = await context.read<DetailWorkshopViewModel>().openMap();

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DetailWorkshopViewModel>();
    final w = vm.workshop;

    return Scaffold(
      backgroundColor: KColors.background,
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12 + MediaQuery.of(context).padding.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: KColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Biaya Pelatihan',
                    style: TextStyle(fontSize: 13, color: KColors.muted),
                  ),
                  Text(
                    vm.priceText,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: KColors.primary,
                    ),
                  ),
                  const Text(
                    'per orang',
                    style: TextStyle(fontSize: 13, color: KColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: PrimaryButton(
                label: 'Daftar Sekarang',
                icon: Icons.calendar_today_outlined,
                onPressed: () => _register(context, w),
              ),
            ),
          ],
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
                      const Icon(Icons.brush_outlined, size: 16, color: KColors.muted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          w.area,
                          style: const TextStyle(fontSize: 14, color: KColors.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    w.title,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: KColors.text,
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
                        color: KColors.text,
                        background: KColors.surface,
                        fontSize: 14,
                      ),
                      Pill(
                        text: w.duration,
                        icon: Icons.schedule,
                        background: KColors.surface,
                        fontSize: 14,
                      ),
                      Pill(
                        text: '${vm.priceText} /orang',
                        icon: Icons.local_offer_outlined,
                        background: KColors.greenSoft,
                        color: KColors.green,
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
                      color: KColors.text,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    w.about,
                    style: const TextStyle(
                      fontSize: 16,
                      color: KColors.muted,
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
                          color: KColors.text,
                        ),
                      ),
                      SectionLabel('PROFIL PENGRAJIN'),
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
                        'Pilih Waktu Kunjungan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: KColors.text,
                        ),
                      ),
                      SectionLabel('TERSEDIA MINGGU INI'),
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
                              color: KColors.surface,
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
                                    color: KColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.time,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: KColors.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.left,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: KColors.muted,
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
                          Row(
                            children: [
                              const Icon(Icons.explore_outlined, color: KColors.primary),
                              const SizedBox(width: 8),
                              const Text(
                                'Peta Lokasi Studio',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: KColors.text,
                                ),
                              ),
                              const Spacer(),
                              Flexible(
                                child: Text(
                                  w.mapNote,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: KColors.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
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
                              color: KColors.primary,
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
            color: KColors.primary,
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
                const Icon(Icons.verified_outlined, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Dipandu Pengrajin Senior Dinoyo',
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
              color: KColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Fasilitas menyeluruh, tanpa biaya tersembunyi',
            style: TextStyle(fontSize: 14, color: KColors.muted),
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
                      color: KColors.greenSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 18, color: KColors.green),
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
                            color: KColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          b.text,
                          style: const TextStyle(
                            fontSize: 14,
                            color: KColors.muted,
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
            backgroundColor: KColors.primarySoft,
            child: Icon(Icons.person, color: KColors.primary, size: 30),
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
                        color: KColors.text,
                      ),
                    ),
                    Pill(
                      text: workshop.instructorRole,
                      background: KColors.primarySoft,
                      color: KColors.primary,
                      fontSize: 11,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  workshop.instructorBio,
                  style: const TextStyle(fontSize: 14, color: KColors.muted),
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
              color: KColors.chip,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: KColors.muted),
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
                    color: KColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    color: KColors.muted,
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
