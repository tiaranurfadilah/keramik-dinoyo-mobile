import 'package:keramik_dinoyo_mobile/config/api_config.dart';
import 'package:keramik_dinoyo_mobile/core/utils/formatters.dart';

class Benefit {
  final String title;
  final String text;

  const Benefit(this.title, this.text);
}

class WorkshopSession {
  final String label;
  final String time;
  final String left;

  const WorkshopSession(this.label, this.time, this.left);
}

class Workshop {
  final String id;
  final String category;
  final String title;
  final String summary;
  final String headline;
  final String about;
  final String studio;
  final String address;
  final String area;
  final String mapNote;
  final String duration;
  final int price;
  final int capacity;
  final double rating;
  final int reviewCount;
  final String image;
  final String mapImage;
  final String slotNote;
  final List<String> tags;
  final List<Benefit> benefits;
  final String instructor;
  final String instructorRole;
  final String instructorBio;
  final List<WorkshopSession> sessions;
  final String date;
  final String whatsapp;

  const Workshop({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.headline,
    required this.about,
    required this.studio,
    required this.address,
    required this.area,
    required this.mapNote,
    required this.duration,
    required this.price,
    required this.capacity,
    required this.rating,
    required this.reviewCount,
    required this.image,
    required this.mapImage,
    required this.slotNote,
    required this.tags,
    required this.benefits,
    required this.instructor,
    required this.instructorRole,
    required this.instructorBio,
    required this.sessions,
    this.date = '',
    this.whatsapp = '',
  });

  factory Workshop.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];

    if (id == null || title is! String || title.trim().isEmpty) {
      throw const FormatException(
        'Format lokakarya dari backend tidak valid.',
      );
    }

    String optional(Object? value, [String fallback = '']) =>
        value is String && value.trim().isNotEmpty
            ? value.trim()
            : fallback;

    final description = optional(
      json['description'],
      'Deskripsi belum tersedia.',
    );

    final instructor = optional(
      json['instructor'],
      'Belum tersedia',
    );

    final location = optional(
      json['location'],
      'Lokasi belum tersedia',
    );

    final date = optional(
      json['date'],
      'Tanggal belum tersedia',
    );

    final start = optional(json['start_time']);
    final end = optional(json['end_time']);
    final timeRange = start.isEmpty || end.isEmpty
        ? 'Jadwal belum tersedia'
        : formatTimeRange(start, end);
    final image = optional(json['image']);
    final whatsapp = optional(json['whatsapp']);

    final rawCapacity = json['capacity'];

    final capacity = rawCapacity is num
        ? rawCapacity.toInt()
        : int.tryParse('$rawCapacity') ?? 0;

    return Workshop(
      id: id.toString(),
      category: 'LOKAKARYA KERAMIK',
      title: title.trim(),
      summary: description,
      headline: title.trim(),
      about: description,
      studio: location,
      address: location,
      area: location,
      mapNote: location,
      duration: timeRange,
      price: 0,
      capacity: capacity,
      rating: 0,
      reviewCount: 0,
      image: image.isEmpty
          ? ''
          : ApiConfig.resolveImageUrl(image),
      mapImage: '',
      slotNote:
          'Tanggal: $date · ${optional(json['status'], 'status belum tersedia')}',
      tags: const [],
      benefits: const [],
      instructor: instructor,
      instructorRole: 'Instruktur lokakarya',
      instructorBio: instructor,
      sessions: start.isEmpty || end.isEmpty
          ? const []
          : [
              WorkshopSession(
                'Sesi',
                timeRange,
                'Kapasitas $capacity orang',
              ),
            ],
      date: date,
      whatsapp: whatsapp,
    );
  }
}

class Tour {
  final String category;
  final String title;
  final String summary;
  final String duration;
  final String priceLabel;
  final double rating;
  final int reviewCount;
  final String image;
  final List<String> tags;

  const Tour({
    required this.category,
    required this.title,
    required this.summary,
    required this.duration,
    required this.priceLabel,
    required this.rating,
    required this.reviewCount,
    required this.image,
    required this.tags,
  });
}

class Registration {
  final String workshopId;
  final String workshopTitle;
  final DateTime visitDate;
  final int participants;
  final String name;
  final String phone;
  final String note;
  final int total;
  final DateTime createdAt;

  const Registration({
    required this.workshopId,
    required this.workshopTitle,
    required this.visitDate,
    required this.participants,
    required this.name,
    required this.phone,
    required this.note,
    required this.total,
    required this.createdAt,
  });
}

class Review {
  final String? id;
  final String target;
  final String userName;
  final int rating;
  final List<String> tags;
  final String text;
  final DateTime createdAt;

  const Review({
    this.id,
    required this.target,
    this.userName = '',
    required this.rating,
    required this.tags,
    required this.text,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final rawTags = json['tags'];

    return Review(
      id: json['id']?.toString(),
      target: 'Pengalaman di Kampung Keramik Dinoyo',
      userName: user is Map
          ? (user['name']?.toString() ?? '')
          : '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      tags: rawTags is List
          ? rawTags.whereType<String>().toList()
          : [],
      text: json['comment']?.toString() ?? '',
      createdAt: DateTime.tryParse(
            json['created_at']?.toString() ?? '',
          )?.toLocal() ??
          DateTime.now(),
    );
  }
}
