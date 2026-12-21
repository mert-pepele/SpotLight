import '../core/constants/statuses.dart';
import '../core/utils/map_utils.dart';

/// submissions koleksiyonu. Kimlik: {filmId}_{editionId} (DI-01).
class Submission {
  const Submission({
    required this.id,
    required this.filmId,
    required this.filmTitle,
    required this.ownerId,
    required this.editionId,
    required this.editionTitle,
    required this.categoryId,
    required this.categoryName,
    required this.status,
    this.submittedAt,
    this.decidedAt,
    this.createdAt,
  });

  factory Submission.fromMap(String id, Map<String, dynamic> map) {
    return Submission(
      id: id,
      filmId: readString(map, 'filmId'),
      filmTitle: readString(map, 'filmTitle'),
      ownerId: readString(map, 'ownerId'),
      editionId: readString(map, 'editionId'),
      editionTitle: readString(map, 'editionTitle'),
      categoryId: readString(map, 'categoryId'),
      categoryName: readString(map, 'categoryName'),
      status: SubmissionStatus.fromValue(readString(map, 'status')),
      submittedAt: readDate(map, 'submittedAt'),
      decidedAt: readDate(map, 'decidedAt'),
      createdAt: readDate(map, 'createdAt'),
    );
  }

  final String id;
  final String filmId;
  final String filmTitle;
  final String ownerId;
  final String editionId;
  final String editionTitle;
  final String categoryId;
  final String categoryName;
  final SubmissionStatus status;
  final DateTime? submittedAt;
  final DateTime? decidedAt;
  final DateTime? createdAt;

  static String buildId(String filmId, String editionId) => '${filmId}_$editionId';

  /// BR-05: Yalnızca taslak başvuru düzenlenebilir veya silinebilir.
  bool get isEditable => status == SubmissionStatus.draft;

  Map<String, dynamic> toMap() {
    return {
      'filmId': filmId,
      'filmTitle': filmTitle,
      'ownerId': ownerId,
      'editionId': editionId,
      'editionTitle': editionTitle,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'status': status.name,
    };
  }
}

/// screening_reviews koleksiyonu. Kimlik: submissionId (DI-02).
class ScreeningReview {
  const ScreeningReview({
    required this.id,
    required this.submissionId,
    required this.editionId,
    required this.screenerId,
    required this.screenerName,
    required this.decision,
    this.note,
    this.createdAt,
  });

  factory ScreeningReview.fromMap(String id, Map<String, dynamic> map) {
    return ScreeningReview(
      id: id,
      submissionId: readString(map, 'submissionId'),
      editionId: readString(map, 'editionId'),
      screenerId: readString(map, 'screenerId'),
      screenerName: readString(map, 'screenerName'),
      decision: SubmissionStatus.fromValue(readString(map, 'decision')),
      note: readOptionalString(map, 'note'),
      createdAt: readDate(map, 'createdAt'),
    );
  }

  final String id;
  final String submissionId;
  final String editionId;
  final String screenerId;
  final String screenerName;
  final SubmissionStatus decision;
  final String? note;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() {
    return {
      'submissionId': submissionId,
      'editionId': editionId,
      'screenerId': screenerId,
      'screenerName': screenerName,
      'decision': decision.name,
      'note': note,
    };
  }
}