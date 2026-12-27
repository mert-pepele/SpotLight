import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../models/festival_models.dart';
import '../models/film_models.dart';
import '../models/submission_models.dart';

/// Başvuru işlemleri. Bkz. FR-SUB-01 – 06
class SubmissionService {
  SubmissionService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection(Collections.submissions);
  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection(Collections.screeningReviews);

  List<Submission> _toSortedList(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final items = snapshot.docs
        .map((doc) => Submission.fromMap(doc.id, doc.data()))
        .toList();
    final fallback = DateTime(2000);
    items.sort(
      (a, b) => (b.createdAt ?? fallback).compareTo(a.createdAt ?? fallback),
    );
    return items;
  }

  /// FR-SUB-05, BR-06
  Future<List<Submission>> getMySubmissions(String ownerId) async {
    final snapshot =
        await _submissions.where('ownerId', isEqualTo: ownerId).get();
    return _toSortedList(snapshot);
  }

  Future<List<Submission>> getFilmSubmissions({
    required String filmId,
    required String ownerId,
  }) async {
    final snapshot = await _submissions
        .where('filmId', isEqualTo: filmId)
        .where('ownerId', isEqualTo: ownerId)
        .get();
    return _toSortedList(snapshot);
  }

  Future<Submission> getSubmission(String id) async {
    final doc = await _submissions.doc(id).get();
    final data = doc.data();
    if (data == null) throw const AppException('Başvuru bulunamadı.');
    return Submission.fromMap(doc.id, data);
  }

  /// FR-SUB-06: Ön eleme kararı ve notu.
  Future<ScreeningReview?> getScreeningReview(String submissionId) async {
    final doc = await _reviews.doc(submissionId).get();
    final data = doc.data();
    return data == null ? null : ScreeningReview.fromMap(doc.id, data);
  }

  /// FR-SUB-01, BR-03, BR-04: Taslak başvuru oluşturur, kimliğini döndürür.
  Future<String> createDraft({
    required Film film,
    required Edition edition,
    required FilmCategory category,
  }) async {
    if (!edition.isAcceptingSubmissions) {
      throw const AppException('Bu dönem başvuru kabul etmiyor.');
    }
    final fitError = validateCategoryFit(film.durationMinutes, category);
    if (fitError != null) throw AppException(fitError);

    final existing = await _submissions
        .where('filmId', isEqualTo: film.id)
        .where('editionId', isEqualTo: edition.id)
        .where('ownerId', isEqualTo: film.ownerId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw const AppException('Bu film bu döneme zaten başvurmuş.');
    }

    final submission = Submission(
      id: Submission.buildId(film.id, edition.id),
      filmId: film.id,
      filmTitle: film.title,
      ownerId: film.ownerId,
      editionId: edition.id,
      editionTitle: edition.title,
      categoryId: category.id,
      categoryName: category.name,
      status: SubmissionStatus.draft,
    );
    await _submissions.doc(submission.id).set({
      ...submission.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return submission.id;
  }

  /// FR-SUB-02, BR-05
  Future<void> changeCategory(
    Submission submission,
    FilmCategory category, {
    required int filmDurationMinutes,
  }) async {
    if (!submission.isEditable) {
      throw const AppException('Yalnızca taslak başvuru düzenlenebilir.');
    }
    final fitError = validateCategoryFit(filmDurationMinutes, category);
    if (fitError != null) throw AppException(fitError);
    await _submissions.doc(submission.id).update({
      'categoryId': category.id,
      'categoryName': category.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// FR-SUB-03, BR-03
  Future<void> submit(Submission submission, Edition edition) async {
    final error = validateSubmit(submission, edition, DateTime.now());
    if (error != null) throw AppException(error);
    await _submissions.doc(submission.id).update({
      'status': SubmissionStatus.submitted.name,
      'submittedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// FR-SUB-04
  Future<void> withdraw(Submission submission, Edition edition) async {
    if (!canWithdraw(submission, edition)) {
      throw const AppException(
        'Başvuru yalnızca ön eleme başlamadan geri çekilebilir.',
      );
    }
    await _submissions.doc(submission.id).update({
      'status': SubmissionStatus.withdrawn.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// FR-SUB-02, BR-05
  Future<void> deleteDraft(Submission submission) async {
    if (!submission.isEditable) {
      throw const AppException('Yalnızca taslak başvuru silinebilir.');
    }
    await _submissions.doc(submission.id).delete();
  }

  // ---------- Kurallar (birim testleriyle doğrulanır) ----------

  static String? validateCategoryFit(
    int filmDurationMinutes,
    FilmCategory category,
  ) {
    if (filmDurationMinutes > category.maxDurationMinutes) {
      return 'Film süresi ($filmDurationMinutes dk) "${category.name}" '
          'kategorisinin sınırını (${category.maxDurationMinutes} dk) aşıyor.';
    }
    return null;
  }

  static String? validateSubmit(
    Submission submission,
    Edition edition,
    DateTime now,
  ) {
    if (submission.status != SubmissionStatus.draft) {
      return 'Yalnızca taslak başvuru gönderilebilir.';
    }
    if (!edition.acceptsSubmissionsAt(now)) {
      return 'Dönemin başvuru süresi kapanmış.';
    }
    return null;
  }

  static bool canWithdraw(Submission submission, Edition edition) {
    return submission.status == SubmissionStatus.submitted &&
        edition.status == EditionStatus.open;
  }
}