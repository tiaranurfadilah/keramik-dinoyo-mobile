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
  });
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
  final String target;
  final int rating;
  final List<String> tags;
  final String text;
  final DateTime createdAt;

  const Review({
    required this.target,
    required this.rating,
    required this.tags,
    required this.text,
    required this.createdAt,
  });
}
