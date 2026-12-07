import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:keramik_dinoyo_mobile/features/profile/viewmodels/account_settings_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key, required this.viewModel});

  final AccountSettingsViewModel viewModel;

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  static const _background = Color(0xFFF7F1E8);
  static const _terracotta = Color(0xFFA65D43);
  static const _darkBrown = Color(0xFF3E3028);

  final _formKey = GlobalKey<FormState>();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  late final _nameController = TextEditingController(
    text: widget.viewModel.rawName.isEmpty ? 'hehe' : widget.viewModel.rawName,
  );
  late final _emailController = TextEditingController(
    text: widget.viewModel.rawEmail.isEmpty
        ? 'hehe@gmail.com'
        : widget.viewModel.rawEmail,
  );
  late final _phoneController = TextEditingController(
    text: widget.viewModel.rawPhone.isEmpty
        ? '08xxxxxxxxxx'
        : widget.viewModel.rawPhone,
  );
  bool _isSaving = false;
  Uint8List? _selectedPhoto;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (mounted) setState(() => _selectedPhoto = bytes);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Foto tidak dapat dipilih: ${error.message}')),
        );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await widget.viewModel.saveProfile(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
      );
      final selectedPhoto = _selectedPhoto;
      if (selectedPhoto != null) {
        widget.viewModel.setProfilePhoto(selectedPhoto);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui!')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Edit Profil',
          style: AppText.sans(
            size: 20,
            weight: FontWeight.w700,
            color: _darkBrown,
          ),
        ),
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: _darkBrown),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileCard(),
                      const SizedBox(height: 18),
                      _buildInformationCard(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _terracotta,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Simpan Perubahan',
                            style: AppText.sans(
                              size: 15,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final name = _nameController.text.trim();
        final initial = name.isEmpty ? 'H' : name[0].toUpperCase();
        final photo = _selectedPhoto ?? widget.viewModel.profilePhoto;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: Stack(
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.sage,
                        shape: BoxShape.circle,
                      ),
                      child: photo == null
                          ? Text(
                              initial,
                              style: AppText.sans(
                                size: 36,
                                weight: FontWeight.w800,
                                color: AppColors.sageDark,
                              ),
                            )
                          : ClipOval(
                              child: Image.memory(
                                photo,
                                width: 82,
                                height: 82,
                                fit: BoxFit.cover,
                              ),
                            ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: _terracotta,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _pickPhoto,
                child: Text(
                  'Ubah Foto',
                  style: AppText.sans(
                    size: 14,
                    weight: FontWeight.w700,
                    color: _terracotta,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          _ProfileField(
            label: 'Nama Lengkap',
            controller: _nameController,
            focusNode: _nameFocusNode,
            keyboardType: TextInputType.name,
            validator: widget.viewModel.validateName,
            onChanged: (_) => setState(() {}),
          ),
          const _InformationDivider(),
          _ProfileField(
            label: 'Alamat email',
            controller: _emailController,
            focusNode: _emailFocusNode,
            keyboardType: TextInputType.emailAddress,
            validator: widget.viewModel.validateEmail,
          ),
          const _InformationDivider(),
          _ProfileField(
            label: 'Nomor WhatsApp',
            controller: _phoneController,
            focusNode: _phoneFocusNode,
            keyboardType: TextInputType.phone,
            validator: widget.viewModel.validatePhone,
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.validator,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputType keyboardType;
  final String? Function(String?) validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 7, left: 2),
            child: Text(
              label,
              style: AppText.sans(
                size: 13,
                weight: FontWeight.w600,
                color: const Color(0xFF3E3028),
              ),
            ),
          ),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType,
            validator: validator,
            onChanged: onChanged,
            style: AppText.sans(
              size: 15,
              weight: FontWeight.w600,
              color: const Color(0xFF3E3028),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFFCFAF7),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE9E1D8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE9E1D8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: _EditProfilScreenState._terracotta),
              ),
              errorMaxLines: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _InformationDivider extends StatelessWidget {
  const _InformationDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, color: Color(0xFFEFE9E2));
  }
}
