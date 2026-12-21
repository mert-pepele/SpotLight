import '../core/utils/map_utils.dart';

/// venues koleksiyonu.
class Venue {
  const Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.capacity,
  });

  factory Venue.fromMap(String id, Map<String, dynamic> map) {
    return Venue(
      id: id,
      name: readString(map, 'name'),
      address: readString(map, 'address'),
      capacity: readInt(map, 'capacity'),
    );
  }

  final String id;
  final String name;
  final String address;
  final int capacity;

  Map<String, dynamic> toMap() {
    return {'name': name, 'address': address, 'capacity': capacity};
  }
}

/// screenings koleksiyonu: gösterim programı.
class Screening {
  const Screening({
    required this.id,
    required this.editionId,
    required this.filmId,
    required this.filmTitle,
    required this.venueId,
    required this.venueName,
    required this.startTime,
    required this.durationMinutes,
  });

  factory Screening.fromMap(String id, Map<String, dynamic> map) {
    return Screening(
      id: id,
      editionId: readString(map, 'editionId'),
      filmId: readString(map, 'filmId'),
      filmTitle: readString(map, 'filmTitle'),
      venueId: readString(map, 'venueId'),
      venueName: readString(map, 'venueName'),
      startTime: readRequiredDate(map, 'startTime'),
      durationMinutes: readInt(map, 'durationMinutes'),
    );
  }

  final String id;
  final String editionId;
  final String filmId;
  final String filmTitle;
  final String venueId;
  final String venueName;
  final DateTime startTime;
  final int durationMinutes;

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));

  /// BR-12: Aynı mekanda zaman aralıkları kesişiyorsa true döner.
  bool overlapsWith(Screening other) {
    if (venueId != other.venueId || id == other.id) return false;
    return startTime.isBefore(other.endTime) && other.startTime.isBefore(endTime);
  }

  Map<String, dynamic> toMap() {
    return {
      'editionId': editionId,
      'filmId': filmId,
      'filmTitle': filmTitle,
      'venueId': venueId,
      'venueName': venueName,
      'startTime': startTime,
      'durationMinutes': durationMinutes,
    };
  }
}

/// favorites koleksiyonu. Kimlik: {userId}_{filmId} (DI-05).
class Favorite {
  const Favorite({
    required this.id,
    required this.userId,
    required this.filmId,
    required this.filmTitle,
    this.posterUrl,
  });

  factory Favorite.fromMap(String id, Map<String, dynamic> map) {
    return Favorite(
      id: id,
      userId: readString(map, 'userId'),
      filmId: readString(map, 'filmId'),
      filmTitle: readString(map, 'filmTitle'),
      posterUrl: readOptionalString(map, 'posterUrl'),
    );
  }

  final String id;
  final String userId;
  final String filmId;
  final String filmTitle;
  final String? posterUrl;

  static String buildId(String userId, String filmId) => '${userId}_$filmId';

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'filmId': filmId,
      'filmTitle': filmTitle,
      'posterUrl': posterUrl,
    };
  }
}