import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/workshop.dart';
import '../../data/repositories/workshop_repository.dart';
import '../../theme/kegiatan_theme.dart';
import '../../utils/formatters.dart';
import '../../viewmodels/workshop_saya_viewmodel.dart';
import '../../widgets/kegiatan_widgets.dart';

class WorkshopSayaScreen extends StatelessWidget {
  const WorkshopSayaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WorkshopSayaViewModel>(
      create: (ctx) => WorkshopSayaViewModel(ctx.read<WorkshopRepository>()),
      child: const _WorkshopSayaView(),
    );
  }
}

class _WorkshopSayaView extends StatelessWidget {
  const _WorkshopSayaView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WorkshopSayaViewModel>();
    final items = vm.items;

    return Scaffold(
      backgroundColor: KColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const KHeader(title: 'Workshop Saya'),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_note_outlined,
                              size: 48,
                              color: KColors.muted,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada workshop terdaftar',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: KColors.text,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Daftar dari tab Kegiatan, lalu pendaftaranmu muncul di sini.',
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
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) => _RegistrationCard(
                        registration: items[index],
                        upcoming: vm.isUpcoming(items[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0] + s.substring(1).toLowerCase();

class _RegistrationCard extends StatelessWidget {
  final Registration registration;
  final bool upcoming;

  const _RegistrationCard({
    required this.registration,
    required this.upcoming,
  });

  @override
  Widget build(BuildContext context) {
    final r = registration;

    return Block(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  r.workshopTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: KColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Pill(
                text: upcoming ? 'Akan datang' : 'Selesai',
                background: upcoming ? KColors.greenSoft : KColors.chip,
                color: upcoming ? KColors.green : KColors.muted,
                fontSize: 12,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Line(
            icon: Icons.calendar_today_outlined,
            text:
                '${_capitalize(hariSingkat(r.visitDate))}, ${tanggalLengkap(r.visitDate)}',
          ),
          const SizedBox(height: 8),
          _Line(
            icon: Icons.groups_outlined,
            text: '${r.participants} peserta',
          ),
          const SizedBox(height: 8),
          _Line(
            icon: Icons.person_outline,
            text: '${r.name} \u00B7 +${r.phone}',
          ),
          if (r.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            _Line(icon: Icons.edit_note, text: r.note),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total estimasi (bayar di tempat)',
                  style: TextStyle(fontSize: 13, color: KColors.muted),
                ),
              ),
              Text(
                rupiah(r.total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: KColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Line({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: KColors.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: KColors.muted,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
