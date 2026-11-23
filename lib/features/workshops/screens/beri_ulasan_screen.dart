import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/viewmodels/review_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/workshops/widgets/workshop_widgets.dart';

class BeriUlasanScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final String image;

  const BeriUlasanScreen({
    super.key,
    this.title = 'Pengalaman di Kampung Keramik Dinoyo',
    this.subtitle = 'Bagikan pengalamanmu setelah berkunjung.',
    this.image = 'assets/images/home2.png',
  });

  @override
  State<BeriUlasanScreen> createState() => _BeriUlasanScreenState();
}

class _BeriUlasanScreenState extends State<BeriUlasanScreen> {
  static const int _maxChars = 400;
  static const List<String> _labels = [
    '',
    'Kurang Memuaskan',
    'Cukup',
    'Baik',
    'Memuaskan',
    'Sangat Memuaskan!',
  ];
  static const List<String> _quickTags = [
    'Ramah',
    'Menarik',
    'Kualitas Bagus',
    'Nyaman',
    'Seru',
    'Kaolin Halus',
  ];
  static const String _draft =
      'Pelayanan para pengrajin sangat ramah dan edukatif. Saya senang belajar teknik putar tanah liat khas Dinoyo.';

  // Keadaan tampilan saja. Aturan dan penyimpanan ada di ReviewViewModel.
  final _textCtrl = TextEditingController();
  final Set<String> _picked = {};
  int _rating = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReviewViewModel>().clearError();
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<ReviewViewModel>();

    final ok = await vm.submit(
      target: widget.title,
      rating: _rating,
      tags: _picked.toList(),
      text: _textCtrl.text,
    );

    if (!mounted || !ok) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terima kasih, ulasanmu sudah terkirim.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewViewModel>();

    return Scaffold(
      backgroundColor: AppColors.workshopBackground,
      body: SafeArea(
        child: Column(
          children: [
            const KHeader(title: 'Beri Ulasan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [
                  Block(
                    child: Row(
                      children: [
                        SizedBox(
                          width: 76,
                          height: 76,
                          child: ArtImage(
                            path: widget.image,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Pill(
                                text: 'Terverifikasi',
                                background: AppColors.successSoft,
                                color: AppColors.success,
                                fontSize: 12,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.workshopText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.workshopMuted,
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
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Column(
                      children: [
                        const SectionLabel('PENILAIAN KESELURUHAN'),
                        const SizedBox(height: 8),
                        const Text(
                          'Bagaimana pengalamanmu?',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.workshopText,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 1; i <= 5; i++)
                              GestureDetector(
                                onTap: () => setState(() => _rating = i),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    i <= _rating
                                        ? Icons.star
                                        : Icons.star_border,
                                    size: 46,
                                    color: AppColors.workshopPrimary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '$_rating.0 \u2022 ${_labels[_rating]}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.workshopPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SectionLabel('PILIHAN CEPAT'),
                      Text(
                        'Bisa pilih lebih dari satu',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.workshopMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final t in _quickTags)
                        GestureDetector(
                          onTap: () => setState(() {
                            if (!_picked.add(t)) _picked.remove(t);
                          }),
                          child: Pill(
                            text: t,
                            icon: _picked.contains(t) ? Icons.check : null,
                            background: _picked.contains(t)
                                ? AppColors.workshopPrimary
                                : AppColors.workshopChip,
                            color: _picked.contains(t)
                                ? Colors.white
                                : AppColors.workshopText,
                            fontSize: 15,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const SectionLabel('CERITAKAN PENGALAMANMU'),
                  const SizedBox(height: 10),
                  Block(
                    color: Colors.white,
                    child: Column(
                      children: [
                        TextField(
                          controller: _textCtrl,
                          maxLines: 5,
                          maxLength: _maxChars,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(fontSize: 16, height: 1.5),
                          decoration: const InputDecoration(
                            hintText: 'Tulis ulasanmu di sini...',
                            border: InputBorder.none,
                            counterText: '',
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_textCtrl.text.length} / $_maxChars',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.workshopMuted,
                              ),
                            ),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _textCtrl.text = _draft),
                              child: const Text(
                                'Gunakan Draf',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.workshopPrimary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionLabel('DOKUMENTASI KARYA (OPSIONAL)'),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Unggah foto butuh paket image_picker. Belum diaktifkan.',
                        ),
                      ),
                    ),
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.workshopSurface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              color: AppColors.workshopPrimary),
                          SizedBox(height: 6),
                          Text(
                            'Tambah',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.workshopPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (vm.error.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      vm.error,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFB42318),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: vm.isSaving ? 'Mengirim...' : 'Kirim Ulasan',
                    icon: vm.isSaving ? null : Icons.send_outlined,
                    onPressed: vm.isSaving ? null : _submit,
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Ulasanmu membantu pelestarian kriya gerabah Dinoyo.',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.workshopMuted),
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
