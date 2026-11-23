import 'package:url_launcher/url_launcher.dart';

import 'package:keramik_dinoyo_mobile/features/workshops/data/models/workshop.dart';

class DetailWorkshopViewModel {
  const DetailWorkshopViewModel(this.workshop);

  final Workshop workshop;

  String get priceText => 'Harga belum tersedia';

  String get ratingText =>
      'Data ulasan belum tersedia';

  String get sessionTimes =>
      workshop.sessions.map((s) => '${s.label} (${s.time})').join(' & ');

  String get capacityText =>
      'Maksimal ${workshop.capacity} orang per sesi agar pendampingan tetap fokus dan personal.';

  /// Membuka lokasi studio di Google Maps. true kalau berhasil dibuka.
  Future<bool> openMap() async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${workshop.studio} ${workshop.address}',
    });

    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
