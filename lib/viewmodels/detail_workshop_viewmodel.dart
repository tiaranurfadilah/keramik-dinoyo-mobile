import 'package:url_launcher/url_launcher.dart';

import '../data/models/workshop.dart';
import '../utils/formatters.dart';

class DetailWorkshopViewModel {
  const DetailWorkshopViewModel(this.workshop);

  final Workshop workshop;

  String get priceText =>
      workshop.price == 0 ? 'Gratis' : rupiah(workshop.price);

  String get ratingText =>
      '${workshop.rating.toStringAsFixed(1)}  (${workshop.reviewCount}+ ulasan)';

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
