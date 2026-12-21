import '../core/utils/map_utils.dart';

/// jury_assignments koleksiyonu. Kimlik: {editionId}_{categoryId}_{juryId} (DI-04).
class JuryAssignment {
  const JuryAssignment({
    required this.id,
    required this.editionId,
    required this.categoryId,
    required this.categoryName,
    required this.juryId,
    required this.juryName,
    required this.assignedBy,
  });

  factory JuryAssignment.fromMap(String id, Map<String, dynamic> map) {
    return JuryAssignment(
      id: id,
      editionId: readString(map, 'editionId'),
      categoryId: readString(map, 'categoryId'),
      categoryName: readString(map, 'categoryName'),
      juryId: readString(map, 'juryId'),
      juryName: readString(map, 'juryName'),
      assignedBy: readString(map, 'assignedBy'),
    );
  }

  final String id;
  final String editionId;
  final String categoryId;
  final String categoryName;
  final String juryId;
  final String juryName;
  final String assignedBy;

  static String buildId(String editionId, String categoryId, String juryId) =>
      '${editionId}_${categoryId}_$juryId';

  Map<String, dynamic> toMap() {
    return {
      'editionId': editionId,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'juryId': juryId,
      'juryName': juryName,
      'assignedBy': assignedBy,
    };
  }
}

/// scores koleksiyonu. Kimlik: {submissionId}_{juryId} (DI-03).
class Score {
  const Score({
    required this.id,
    required this.submissionId,
    required this.editionId,
    required this.categoryId,
    required this.juryId,
    required this.story,
    required this.direction,
    required this.cinematography,
    required this.sound,
    required this.impact,
    this.comment,
  });

  factory Score.fromMap(String id, Map<String, dynamic> map) {
    return Score(
      id: id,
      submissionId: readString(map, 'submissionId'),
      editionId: readString(map, 'editionId'),
      categoryId: readString(map, 'categoryId'),
      juryId: readString(map, 'juryId'),
      story: readInt(map, 'story'),
      direction: readInt(map, 'direction'),
      cinematography: readInt(map, 'cinematography'),
      sound: readInt(map, 'sound'),
      impact: readInt(map, 'impact'),
      comment: readOptionalString(map, 'comment'),
    );
  }

  final String id;
  final String submissionId;
  final String editionId;
  final String categoryId;
  final String juryId;
  final int story;
  final int direction;
  final int cinematography;
  final int sound;
  final int impact;
  final String? comment;

  static const minPoint = 1;
  static const maxPoint = 10;

  static String buildId(String submissionId, String juryId) =>
      '${submissionId}_$juryId';

  double get average => (story + direction + cinematography + sound + impact) / 5;

  Map<String, dynamic> toMap() {
    return {
      'submissionId': submissionId,
      'editionId': editionId,
      'categoryId': categoryId,
      'juryId': juryId,
      'story': story,
      'direction': direction,
      'cinematography': cinematography,
      'sound': sound,
      'impact': impact,
      'average': average,
      'comment': comment,
    };
  }
}

/// awards koleksiyonu.
class Award {
  const Award({
    required this.id,
    required this.editionId,
    required this.name,
    this.categoryId,
    this.winnerSubmissionId,
    this.winnerFilmTitle,
  });

  factory Award.fromMap(String id, Map<String, dynamic> map) {
    return Award(
      id: id,
      editionId: readString(map, 'editionId'),
      name: readString(map, 'name'),
      categoryId: readOptionalString(map, 'categoryId'),
      winnerSubmissionId: readOptionalString(map, 'winnerSubmissionId'),
      winnerFilmTitle: readOptionalString(map, 'winnerFilmTitle'),
    );
  }

  final String id;
  final String editionId;
  final String name;
  final String? categoryId;
  final String? winnerSubmissionId;
  final String? winnerFilmTitle;

  bool get hasWinner => winnerSubmissionId != null;

  Map<String, dynamic> toMap() {
    return {
      'editionId': editionId,
      'name': name,
      'categoryId': categoryId,
      'winnerSubmissionId': winnerSubmissionId,
      'winnerFilmTitle': winnerFilmTitle,
    };
  }
}