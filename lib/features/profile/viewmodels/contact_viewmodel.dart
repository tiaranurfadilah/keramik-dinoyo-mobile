import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:keramik_dinoyo_mobile/features/catalog/data/models/product.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/models/studio.dart';
import 'package:keramik_dinoyo_mobile/features/catalog/data/repositories/catalog_repository.dart';

enum ContactMethod { whatsapp, phone }

enum ContactResult { opened, noNumber, failed }

class ContactViewModel extends ChangeNotifier {
  ContactViewModel({
    required this.product,
    required CatalogRepository catalog,
  }) : studio = catalog.studioOf(product.shopName);

  final Product product;
  final Studio studio;

  ContactMethod _method = ContactMethod.whatsapp;

  ContactMethod get method => _method;

  String get _digits => (studio.phone ?? '').replaceAll(RegExp(r'[^0-9]'), '');

  bool get hasPhone => _digits.isNotEmpty;

  String get whatsappSubtitle =>
      hasPhone ? '+$_digits' : 'Nomor WhatsApp belum diisi';

  String get phoneSubtitle => hasPhone
      ? 'Bicara langsung dengan pengrajin'
      : 'Nomor telepon belum diisi';

  String get _firstName {
    final name = product.shopName;

    if (name.startsWith('Studio ')) return name.substring('Studio '.length);
    if (name.startsWith('Toko Keramik ')) {
      return name.substring('Toko Keramik '.length);
    }
    return name;
  }

  String get message =>
      'Halo $_firstName, saya tertarik dengan ${product.name} '
      '(${formatRupiah(product.price)}) yang ada di aplikasi Kampung Keramik '
      'Dinoyo. Apakah produknya masih tersedia?';

  void select(ContactMethod value) {
    _method = value;
    notifyListeners();
  }

  Future<void> copyMessage() async {
    await Clipboard.setData(ClipboardData(text: message));
  }

  Future<ContactResult> proceed() async {
    if (!hasPhone) return ContactResult.noNumber;

    final uri = _method == ContactMethod.whatsapp
        ? Uri.https('wa.me', '/$_digits', {'text': message})
        : Uri(scheme: 'tel', path: '+$_digits');

    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      return ok ? ContactResult.opened : ContactResult.failed;
    } catch (_) {
      return ContactResult.failed;
    }
  }
}
