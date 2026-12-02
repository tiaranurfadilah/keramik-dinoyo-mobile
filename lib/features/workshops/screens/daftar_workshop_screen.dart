import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/viewmodels/daftar_workshop_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/widgets/workshop_widgets.dart';

class DaftarWorkshopScreen extends StatelessWidget {
  final Workshop workshop;

  const DaftarWorkshopScreen({super.key, required this.workshop});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DaftarWorkshopViewModel>(
      create: (_) => DaftarWorkshopViewModel(workshop: workshop),
      child: const _DaftarWorkshopView(),
    );
  }
}

class _DaftarWorkshopView extends StatefulWidget {
  const _DaftarWorkshopView();

  @override
  State<_DaftarWorkshopView> createState() => _DaftarWorkshopViewState();
}

class _DaftarWorkshopViewState extends State<_DaftarWorkshopView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint, IconData icon,
      {bool phone = false}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.workshopSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      prefixIcon: phone
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone_outlined, color: AppColors.workshopMuted),
                  SizedBox(width: 6),
                  Text(
                    '+62',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.workshopText,
                    ),
                  ),
                ],
              ),
            )
          : Icon(icon, color: AppColors.workshopMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            const BorderSide(color: AppColors.workshopPrimary, width: 1.5),
      ),
    );
  }

  Future<void> _submit(DaftarWorkshopViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await vm.sendToWhatsApp(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      note: _noteCtrl.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'WhatsApp berhasil dibuka. Silakan kirim pesan pendaftaran.'),
        ),
      );
    } else if (vm.error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DaftarWorkshopViewModel>();
    final w = vm.workshop;

    return Scaffold(
      backgroundColor: AppColors.workshopBackground,
      body: SafeArea(
        child: Column(
          children: [
            const KHeader(title: 'Daftar Workshop'),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  children: [
                    Block(
                      color: AppColors.workshopPrimarySoft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppColors.workshopPrimary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Isi rincian pendaftaran. Setelah menekan tombol, WhatsApp pengrajin akan terbuka dengan pesan yang sudah disiapkan.',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.workshopText,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Block(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 84,
                            height: 84,
                            child: ArtImage(
                              path: w.image,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Pill(
                                  text: 'FORM PENDAFTARAN',
                                  background: AppColors.successSoft,
                                  color: AppColors.success,
                                  fontSize: 11,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  w.title,
                                  style: AppText.sans(
                                    size: 20,
                                    weight: FontWeight.w800,
                                    color: AppColors.workshopText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${w.duration} · ${w.area}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.workshopMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  w.price > 0
                                      ? '${rupiah(w.price)} / orang'
                                      : 'Biaya belum tersedia',
                                  style: AppText.sans(
                                    size: 18,
                                    weight: FontWeight.w800,
                                    color: AppColors.workshopPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Pilih Tanggal Kunjungan',
                          style: AppText.sans(
                            size: 18,
                            weight: FontWeight.w800,
                            color: AppColors.workshopText,
                          ),
                        ),
                        SectionLabel(bulanTahun(vm.dates.first)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (var i = 0; i < vm.dates.length; i++)
                          Expanded(
                            child: GestureDetector(
                              onTap: () => vm.selectDate(i),
                              child: Container(
                                margin: EdgeInsets.only(
                                  right: i == vm.dates.length - 1 ? 0 : 10,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: vm.dateIndex == i
                                      ? AppColors.workshopPrimary
                                      : AppColors.workshopSurface,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      hariSingkat(vm.dates[i]),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: vm.dateIndex == i
                                            ? Colors.white
                                            : AppColors.workshopMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tanggalSingkat(vm.dates[i]),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: vm.dateIndex == i
                                            ? Colors.white
                                            : AppColors.workshopText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            size: 18, color: AppColors.workshopMuted),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tanggal dan ketersediaan sesi masih perlu dikonfirmasi dengan studio.',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.workshopMuted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Block(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Jumlah Peserta',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.workshopText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  w.capacity > 0
                                      ? 'Maks. ${w.capacity} orang'
                                      : 'Kapasitas belum tersedia',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.workshopMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: vm.canDecrease ? vm.decrease : null,
                            icon: const Icon(Icons.remove),
                          ),
                          SizedBox(
                            width: 40,
                            child: Text(
                              '${vm.count}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: vm.canIncrease ? vm.increase : null,
                            icon: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Data Pemesan',
                      style: AppText.sans(
                        size: 22,
                        weight: FontWeight.w800,
                        color: AppColors.workshopText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Nama Lengkap',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration:
                          _decoration('Nama lengkap', Icons.person_outline),
                      validator: vm.validateName,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Nomor WhatsApp',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: _decoration(
                        '81234567890',
                        Icons.phone_outlined,
                        phone: true,
                      ),
                      validator: vm.validatePhone,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Nomor WhatsApp peserta untuk dihubungi pengrajin.',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.workshopMuted),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Catatan Khusus (Opsional)',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _noteCtrl,
                      maxLines: 4,
                      decoration: _decoration(
                        'Misal: preferensi sesi pagi/sore atau membawa anak usia 10 tahun...',
                        Icons.edit_note,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Block(
                      color: AppColors.successSoft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.chat_outlined,
                              color: AppColors.success, size: 28),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Konfirmasi Pendaftaran',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.success,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Pendaftaran akan dikirim melalui WhatsApp. Pastikan kembali jadwal, biaya, dan ketersediaan dengan pengrajin.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.success,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Block(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final total = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total Estimasi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.workshopMuted,
                                    ),
                                  ),
                                  Text(
                                    w.price > 0
                                        ? rupiah(vm.total)
                                        : 'Belum tersedia',
                                    style: AppText.sans(
                                      size: w.price > 0 ? 30 : 20,
                                      weight: FontWeight.w800,
                                      color: AppColors.workshopPrimary,
                                    ),
                                  ),
                                ],
                              );

                              final status = Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${vm.count} Peserta',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'KIRIM VIA WHATSAPP',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              );

                              if (constraints.maxWidth < 340) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    total,
                                    const SizedBox(height: 12),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: status,
                                    ),
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(child: total),
                                  status,
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(
                            label: vm.isSaving
                                ? 'Membuka WhatsApp...'
                                : 'Daftar via WhatsApp',
                            icon: Icons.chat,
                            onPressed: vm.isSaving ? null : () => _submit(vm),
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 18,
                                color: AppColors.workshopMuted,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Pesan akan terbuka di WhatsApp. Tekan Kirim di WhatsApp untuk mengirim pendaftaran kepada pengrajin.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.workshopMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
