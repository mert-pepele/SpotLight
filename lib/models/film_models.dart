import '../core/utils/map_utils.dart';

/// films koleksiyonu.
class Film {
  const Film({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.synopsis,
    required this.durationMinutes,
    required this.productionYear,
    required this.language,
    required this.genre,
    required this.videoUrl,
    required this.isPublic,
    this.posterUrl,
  });

  factory Film.fromMap(String id, Map<String, dynamic> map) {
    return Film(
      id: id,
      ownerId: readString(map, 'ownerId'),
      ownerName: readString(map, 'ownerName'),
      title: readString(map, 'title'),
      synopsis: readString(map, 'synopsis'),
      durationMinutes: readInt(map, 'durationMinutes'),
      productionYear: readInt(map, 'productionYear'),
      language: readString(map, 'language'),
      genre: readString(map, 'genre'),
      videoUrl: readString(map, 'videoUrl'),
      isPublic: readBool(map, 'isPublic'),
      posterUrl: readOptionalString(map, 'posterUrl'),
    );
  }

  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String synopsis;
  final int durationMinutes;
  final int productionYear;
  final String language;
  final String genre;
  final String videoUrl;
  final bool isPublic;
  final String? posterUrl;

  static const genres = [
    'Dram',
    'Komedi',
    'Belgesel',
    'Animasyon',
    'Korku',
    'Bilim Kurgu',
    'Deneysel',
  ];

  Film copyWith({String? id}) {
    return Film(
      id: id ?? this.id,
      ownerId: ownerId,
      ownerName: ownerName,
      title: title,
      synopsis: synopsis,
      durationMinutes: durationMinutes,
      productionYear: productionYear,
      language: language,
      genre: genre,
      videoUrl: videoUrl,
      isPublic: isPublic,
      posterUrl: posterUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'title': title,
      'synopsis': synopsis,
      'durationMinutes': durationMinutes,
      'productionYear': productionYear,
      'language': language,
      'genre': genre,
      'videoUrl': videoUrl,
      'isPublic': isPublic,
      'posterUrl': posterUrl,
    };
  }
}

/// crew_members koleksiyonu.
class CrewMember {
  const CrewMember({
    required this.id,
    required this.filmId,
    required this.ownerId,
    required this.fullName,
    required this.job,
    required this.order,
  });

  factory CrewMember.fromMap(String id, Map<String, dynamic> map) {
    return CrewMember(
      id: id,
      filmId: readString(map, 'filmId'),
      ownerId: readString(map, 'ownerId'),
      fullName: readString(map, 'fullName'),
      job: readString(map, 'job'),
      order: readInt(map, 'order'),
    );
  }

  final String id;
  final String filmId;
  final String ownerId;
  final String fullName;
  final String job;
  final int order;

  Map<String, dynamic> toMap() {
    return {
      'filmId': filmId,
      'ownerId': ownerId,
      'fullName': fullName,
      'job': job,
      'order': order,
    };
  }
}