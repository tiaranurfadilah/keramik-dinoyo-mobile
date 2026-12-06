import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/repositories/auth_repository.dart';
import 'package:keramik_dinoyo_mobile/features/auth/data/services/auth_service.dart';
import 'package:keramik_dinoyo_mobile/features/profile/screens/edit_profil_screen.dart';
import 'package:keramik_dinoyo_mobile/features/profile/screens/pengaturan_akun_screen.dart';
import 'package:keramik_dinoyo_mobile/features/profile/screens/ubah_kata_sandi_screen.dart';
import 'package:keramik_dinoyo_mobile/features/profile/viewmodels/account_settings_viewmodel.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> delete() async {}
}

AuthService _service() {
  final tokenStore = _MemoryTokenStore();
  final apiClient = ApiClient(
    baseUrl: 'http://localhost:5050/api',
    tokenStorage: tokenStore,
    client: MockClient((_) async => http.Response('{}', 200)),
  );
  return AuthService(apiClient: apiClient, tokenStorage: tokenStore)
    ..currentName = 'hehe'
    ..currentEmail = 'hehe@gmail.com'
    ..currentPhone = '08xxxxxxxxxx';
}

Widget _app(AuthRepository repository) {
  return Provider<AuthRepository>.value(
    value: repository,
    child: const MaterialApp(home: PengaturanAkunScreen()),
  );
}

void main() {
  testWidgets('opens personal information from account settings', (
    tester,
  ) async {
    final service = _service();
    await tester.pumpWidget(_app(AuthRepository(service: service)));

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    expect(find.byType(EditProfilScreen), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('hehe'), findsOneWidget);
    expect(find.text('hehe@gmail.com'), findsOneWidget);
    expect(find.text('08xxxxxxxxxx'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
  });

  testWidgets('saves edited information and confirms success', (tester) async {
    final service = _service();
    await tester.pumpWidget(_app(AuthRepository(service: service)));

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Hana');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(service.currentName, 'Hana');
    expect(find.text('Profil berhasil diperbarui!'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Hana'), findsOneWidget);
    expect(find.text('hehe@gmail.com'), findsOneWidget);
  });

  testWidgets('requires all profile fields before saving', (tester) async {
    final service = _service();
    service
      ..currentName = ''
      ..currentEmail = ''
      ..currentPhone = '';
    final viewModel = AccountSettingsViewModel(
      AuthRepository(service: service),
    );
    await tester.pumpWidget(
      MaterialApp(home: EditProfilScreen(viewModel: viewModel)),
    );

    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.enterText(find.byType(TextFormField).at(1), '');
    await tester.enterText(find.byType(TextFormField).at(2), '');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Nomor WhatsApp wajib diisi.'), findsOneWidget);
    expect(find.text('Profil berhasil diperbarui!'), findsNothing);
  });

  testWidgets('opens password change screen and validates inputs', (
    tester,
  ) async {
    await tester.pumpWidget(_app(AuthRepository(service: _service())));

    await tester.ensureVisible(find.text('Ubah kata sandi'));
    await tester.tap(find.text('Ubah kata sandi'));
    await tester.pumpAndSettle();

    expect(find.byType(UbahKataSandiScreen), findsOneWidget);
    expect(find.text('Jaga keamanan akunmu'), findsOneWidget);
    expect(find.text('Masukkan kata sandi saat ini'), findsOneWidget);
    expect(find.text('Masukkan kata sandi baru'), findsOneWidget);
    expect(find.text('Masukkan ulang kata sandi baru'), findsOneWidget);

    await tester.tap(find.text('Simpan Kata Sandi'));
    await tester.pumpAndSettle();

    expect(find.text('Kata sandi saat ini wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi baru wajib diisi.'), findsOneWidget);
    expect(find.text('Konfirmasi kata sandi wajib diisi.'), findsOneWidget);
    expect(find.text('Kata Sandi Berhasil Diubah!'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), 'oldPass1');
    await tester.enterText(find.byType(TextFormField).at(1), 'short');
    await tester.enterText(find.byType(TextFormField).at(2), 'different');
    await tester.tap(find.text('Simpan Kata Sandi'));
    await tester.pumpAndSettle();

    expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
    expect(find.text('Konfirmasi kata sandi tidak sama.'), findsOneWidget);
    expect(find.text('Kata Sandi Berhasil Diubah!'), findsNothing);
  });

  testWidgets('shows completion only after a valid password change', (
    tester,
  ) async {
    await tester.pumpWidget(_app(AuthRepository(service: _service())));

    await tester.ensureVisible(find.text('Ubah kata sandi'));
    await tester.tap(find.text('Ubah kata sandi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'oldPass1');
    await tester.enterText(find.byType(TextFormField).at(1), 'newPass123');
    await tester.enterText(find.byType(TextFormField).at(2), 'newPass123');
    final visibilityButton = tester.widget<IconButton>(
      find
          .ancestor(
            of: find.byIcon(Icons.visibility_outlined).first,
            matching: find.byType(IconButton),
          )
          .first,
    );
    visibilityButton.onPressed!();
    await tester.pump();

    expect(
      tester.widget<EditableText>(find.byType(EditableText).first).obscureText,
      isFalse,
    );

    await tester.tap(find.text('Simpan Kata Sandi'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Kata Sandi Berhasil Diubah!'), findsOneWidget);
    expect(find.text('Kata sandi akunmu telah diperbarui.'), findsOneWidget);
    expect(find.text('Kembali ke Pengaturan'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan Akun'), findsOneWidget);
  });
}
