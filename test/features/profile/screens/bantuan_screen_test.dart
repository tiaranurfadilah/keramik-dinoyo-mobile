import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:keramik_dinoyo_mobile/features/profile/screens/bantuan_screen.dart';

void main() {
  testWidgets('shows help topics and expands an answer', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: BantuanScreen()),
    );

    expect(find.text('Pertanyaan yang sering ditanyakan'), findsOneWidget);
    expect(find.text('Bagaimana cara menghubungi pengrajin?'), findsOneWidget);
    expect(
      find.textContaining('kontak bantuan aplikasi belum tersedia.'),
      findsNothing,
    );

    await tester.tap(find.text('Bagaimana cara menghubungi pengrajin?'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('kontak bantuan aplikasi belum tersedia.'),
      findsOneWidget,
    );
  });
}
