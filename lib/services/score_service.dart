import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../models/festival_models.dart';
import '../models/jury_models.dart';
import '../models/submission_models.dart';

/// Jüri puanlama işlemleri. Bkz. FR-JURY-02 – 04
class ScoreService {
  ScoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _assignments =>
      _firestore.collection(Collections.juryAssignments);
  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection(Collections.submissions);
  CollectionReference<Map<String, dynamic>> get _scores =>
      _firestore.collection(Collections.scores);

  /// Jürinin kendi atamaları.
  Future<List<JuryAssignment>> getMyAssignments(String juryId) async {
    final snapshot =
        await _assignments.where('juryId', isEqualTo: juryId).get();
    final items = snapshot.docs
        .map((doc) => JuryAssignment.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.categoryName.compareTo(b.categoryName));
    return items;
  }

  /// FR-JURY-02, BR-08: Kategorinin seçki başvuruları.
  Future<List<Submission>> getShortlisted({
    required String editionId,
    required String categoryId,
  }) async {
    final snapshot = await _submissions
        .where('editionId', isEqualTo: editionId)
        .where('categoryId', isEqualTo: categoryId)
        .where('status', isEqualTo: SubmissionStatus.shortlisted.name)
        .get();
    final items = snapshot.docs
        .map((doc) => Submission.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.filmTitle.compareTo(b.filmTitle));
    return items;
  }

  /// BR-10: Jüri yalnızca kendi puanlarını okur. Anahtar: submissionId.
  Future<Map<String, Score>> getMyScores(String juryId) async {
    final snapshot = await _scores.where('juryId', isEqualTo: juryId).get();
    final result = <String, Score>{};
    for (final doc in snapshot.docs) {
      final score = Score.fromMap(doc.id, doc.data());
      result[score.submissionId] = score;
    }
    return result;
  }

  /// FR-JURY-03, FR-JURY-04, BR-09, DI-03
  Future<void> saveScore(
    Score score,
    Edition edition, {
    required bool isUpdate,
  }) async {
    final error = validateScore(score, edition);
    if (error != null) throw AppException(error);
    final ref = _scores.doc(Score.buildId(score.submissionId, score.juryId));
    if (isUpdate) {
      await ref.update({
        ...score.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.set({
        ...score.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// BR-09, DI-10. Hata yoksa null döner.
  static String? validateScore(Score score, Edition edition) {
    if (edition.status != EditionStatus.judging) {
      return 'Puanlama yalnızca jüri değerlendirmesi aşamasında yapılabilir.';
    }
    final points = [
      score.story,
      score.direction,
      score.cinematography,
      score.sound,
      score.impact,
    ];
    final outOfRange = points.any(
      (point) => point < Score.minPoint || point > Score.maxPoint,
    );
    if (outOfRange) return 'Puanlar 1 ile 10 arasında olmalıdır.';
    return null;
  }
}