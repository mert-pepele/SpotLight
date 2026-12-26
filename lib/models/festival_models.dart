import '../core/constants/statuses.dart';
import '../core/utils/map_utils.dart';

/// festivals koleksiyonu.
class Festival {
  const Festival({
    required this.id,
    required this.name,
    required this.city,
    required this.description,
    required this.createdBy,
    this.logoUrl,
  });

  factory Festival.fromMap(String id, Map<String, dynamic> map) {
    return Festival(
      id: id,
      name: readString(map, 'name'),
      city: readString(map, 'city'),
      description: readString(map, 'description'),
      createdBy: readString(map, 'createdBy'),
      logoUrl: readOptionalString(map, 'logoUrl'),
    );
  }

  final String id;
  final String name;
  final String city;
  final String description;
  final String createdBy;
  final String? logoUrl;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'city': city,
      'description': description,
      'createdBy': createdBy,
      'logoUrl': logoUrl,
    };
  }
}

/// editions koleksiyonu: festivalin yıllık dönemi.
class Edition {
  const Edition({
    required this.id,
    required this.festivalId,
    required this.festivalName,
    required this.year,
    required this.title,
    required this.status,
    required this.submissionStart,
    required this.submissionEnd,
    required this.festivalStart,
    required this.festivalEnd,
    required this.createdBy,
  });

  factory Edition.fromMap(String id, Map<String, dynamic> map) {
    return Edition(
      id: id,
      festivalId: readString(map, 'festivalId'),
      festivalName: readString(map, 'festivalName'),
      year: readInt(map, 'year'),
      title: readString(map, 'title'),
      status: EditionStatus.fromValue(readString(map, 'status')),
      submissionStart: readRequiredDate(map, 'submissionStart'),
      submissionEnd: readRequiredDate(map, 'submissionEnd'),
      festivalStart: readRequiredDate(map, 'festivalStart'),
      festivalEnd: readRequiredDate(map, 'festivalEnd'),
      createdBy: readString(map, 'createdBy'),
    );
  }

  final String id;
  final String festivalId;
  final String festivalName;
  final int year;
  final String title;
  final EditionStatus status;
  final DateTime submissionStart;
  final DateTime submissionEnd;
  final DateTime festivalStart;
  final DateTime festivalEnd;
  final String createdBy;

  /// BR-03: Dönem açıksa ve başvuru bitiş tarihi geçmediyse başvuru alınır.
  bool acceptsSubmissionsAt(DateTime time) {
    return status == EditionStatus.open && time.isBefore(submissionEnd);
  }

  bool get isAcceptingSubmissions => acceptsSubmissionsAt(DateTime.now());

  Edition copyWith({String? id, EditionStatus? status}) {
    return Edition(
      id: id ?? this.id,
      festivalId: festivalId,
      festivalName: festivalName,
      year: year,
      title: title,
      status: status ?? this.status,
      submissionStart: submissionStart,
      submissionEnd: submissionEnd,
      festivalStart: festivalStart,
      festivalEnd: festivalEnd,
      createdBy: createdBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'festivalId': festivalId,
      'festivalName': festivalName,
      'year': year,
      'title': title,
      'status': status.name,
      'submissionStart': submissionStart,
      'submissionEnd': submissionEnd,
      'festivalStart': festivalStart,
      'festivalEnd': festivalEnd,
      'createdBy': createdBy,
    };
  }
}

/// categories koleksiyonu. Flutter'daki Category sınıfıyla çakışmaması için FilmCategory.
class FilmCategory {
  const FilmCategory({
    required this.id,
    required this.editionId,
    required this.name,
    required this.maxDurationMinutes,
    this.description,
  });

  factory FilmCategory.fromMap(String id, Map<String, dynamic> map) {
    return FilmCategory(
      id: id,
      editionId: readString(map, 'editionId'),
      name: readString(map, 'name'),
      maxDurationMinutes: readInt(map, 'maxDurationMinutes'),
      description: readOptionalString(map, 'description'),
    );
  }

  final String id;
  final String editionId;
  final String name;
  final int maxDurationMinutes;
  final String? description;

  Map<String, dynamic> toMap() {
    return {
      'editionId': editionId,
      'name': name,
      'maxDurationMinutes': maxDurationMinutes,
      'description': description,
    };
  }
}