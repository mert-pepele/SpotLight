import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../models/festival_models.dart';
import '../models/submission_models.dart';
import '../models/system_models.dart';
import 'audit_service.dart';
import 'notification_service.dart';
import 'session_service.dart';

/// Ön eleme işlemleri. Bkz. FR-SCR-01, FR-SCR-02
class ScreeningService {
  ScreeningService({
    FirebaseFirestore? firestore,
    AuditService? auditService,
    NotificationService? notificationService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _audit = auditService ?? AuditService(),
        _notifications = notificationService ?? NotificationService();

  final FirebaseFirestore _firestore;
  final AuditService _audit;
  final NotificationService _notifications;

  /// FR-SCR-01: Dönemin gönderilmiş başvuruları (taslaklar hariç).
  Future<List<Submission>> getEditionSubmissions(String editionId) async {
    final snapshot = await _firestore
        .collection(Collections.submissions)
        .where('editionId', isEqualTo: editionId)
        .get();
    final items = snapshot.docs
        .map((doc) => Submission.fromMap(doc.id, doc.data()))
        .where((submission) => submission.status != SubmissionStatus.draft)
        .toList();
    final fallback = DateTime(2000);
    items.sort(
      (a, b) => (a.submittedAt ?? fallback).compareTo(b.submittedAt ?? fallback),
    );
    return items;
  }

  /// FR-SCR-02, BR-07: Kararı tek bir toplu işlemde kaydeder.
  Future<void> decide({
    required Submission submission,
    required Edition edition,
    required SubmissionStatus decision,
    String? note,
  }) async {
    final error = validateDecision(
      submission: submission,
      edition: edition,
      decision: decision,
      note: note,
    );
    if (error != null) throw AppException(error);
    final user = SessionService.instance.user;
    if (user == null) throw const AppException('Oturum bulunamadı.');

    final trimmedNote = note?.trim() ?? '';
    final review = ScreeningReview(
      id: submission.id,
      submissionId: submission.id,
      editionId: submission.editionId,
      screenerId: user.id,
      screenerName: user.fullName,
      decision: decision,
      note: trimmedNote.isEmpty ? null : trimmedNote,
    );
    final accepted = decision == SubmissionStatus.shortlisted;

    final batch = _firestore.batch();
    batch.set(
      _firestore.collection(Collections.screeningReviews).doc(submission.id),
      {...review.toMap(), 'createdAt': FieldValue.serverTimestamp()},
    );
    batch.update(
      _firestore.collection(Collections.submissions).doc(submission.id),
      {
        'status': decision.name,
        'decidedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
    if (accepted) {
      batch.update(
        _firestore.collection(Collections.films).doc(submission.filmId),
        {'isPublic': true, 'updatedAt': FieldValue.serverTimestamp()},
      );
    }
    await batch.commit();

    await _audit.log(
      action: AuditLog.actionScreeningDecided,
      targetCollection: Collections.submissions,
      targetId: submission.id,
      details: '${submission.filmTitle}: ${decision.label}',
    );
    await _notifications.send(
      userId: submission.ownerId,
      type: AppNotification.typeSubmission,
      title: 'Başvurun değerlendirildi',
      message: accepted
          ? '"${submission.filmTitle}" ${submission.editionTitle} seçkisine kaldı. Tebrikler!'
          : '"${submission.filmTitle}" ${submission.editionTitle} seçkisine kalmadı.'
              '${trimmedNote.isEmpty ? '' : ' Not: $trimmedNote'}',
    );
  }

  /// BR-07 ve dönem durumu kontrolü. Hata yoksa null döner.
  static String? validateDecision({
    required Submission submission,
    required Edition edition,
    required SubmissionStatus decision,
    String? note,
  }) {
    if (submission.status != SubmissionStatus.submitted) {
      return 'Yalnızca gönderilmiş başvurulara karar verilebilir.';
    }
    if (edition.status != EditionStatus.screening) {
      return 'Dönem ön eleme aşamasında değil.';
    }
    if (decision != SubmissionStatus.shortlisted &&
        decision != SubmissionStatus.rejected) {
      return 'Geçersiz karar.';
    }
    if (decision == SubmissionStatus.rejected &&
        (note == null || note.trim().isEmpty)) {
      return 'Reddetme kararında not zorunludur.';
    }
    return null;
  }
}