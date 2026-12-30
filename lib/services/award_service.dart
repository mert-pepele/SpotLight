import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../models/festival_models.dart';
import '../models/jury_models.dart';
import '../models/submission_models.dart';
import '../models/system_models.dart';
import 'audit_service.dart';
import 'notification_service.dart';

/// Puan sıralamasında bir film.
class RankingEntry {
  const RankingEntry({
    required this.submission,
    required this.average,
    required this.juryCount,
  });

  final Submission submission;
  final double average;
  final int juryCount;
}

/// Ödül ve sonuç işlemleri. Bkz. FR-AWD-01 – 03
class AwardService {
  AwardService({
    FirebaseFirestore? firestore,
    AuditService? auditService,
    NotificationService? notificationService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _audit = auditService ?? AuditService(),
        _notifications = notificationService ?? NotificationService();

  final FirebaseFirestore _firestore;
  final AuditService _audit;
  final NotificationService _notifications;

  CollectionReference<Map<String, dynamic>> get _awards =>
      _firestore.collection(Collections.awards);
  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection(Collections.submissions);
  CollectionReference<Map<String, dynamic>> get _scores =>
      _firestore.collection(Collections.scores);

  Future<List<Award>> getAwards(String editionId) async {
    final snapshot =
        await _awards.where('editionId', isEqualTo: editionId).get();
    final items =
        snapshot.docs.map((doc) => Award.fromMap(doc.id, doc.data())).toList();
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  /// FR-AWD-01
  Future<void> saveAward(Award award) async {
    final data = {
      ...award.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (award.id.isEmpty) {
      await _awards.add({...data, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _awards.doc(award.id).update(data);
    }
  }

  /// FR-AWD-02, BR-11: Kazananı seçer ve denetim kaydına yazar.
  Future<void> setWinner(Award award, Submission winner) async {
    final error = validateWinner(award, winner);
    if (error != null) throw AppException(error);
    await _awards.doc(award.id).update({
      'winnerSubmissionId': winner.id,
      'winnerFilmTitle': winner.filmTitle,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(
      action: AuditLog.actionAwardDecided,
      targetCollection: Collections.awards,
      targetId: award.id,
      details: '${award.name}: ${winner.filmTitle}',
    );
  }

  Future<void> deleteAward(Award award) {
    return _awards.doc(award.id).delete();
  }

  /// FR-AWD-02: Seçki filmlerinin jüri ortalamasına göre sıralaması.
  Future<List<RankingEntry>> getRanking(String editionId) async {
    final submissions = await _submissions
        .where('editionId', isEqualTo: editionId)
        .where('status', isEqualTo: SubmissionStatus.shortlisted.name)
        .get();
    final scores = await _scores.where('editionId', isEqualTo: editionId).get();
    return buildRanking(
      submissions.docs
          .map((doc) => Submission.fromMap(doc.id, doc.data()))
          .toList(),
      scores.docs.map((doc) => Score.fromMap(doc.id, doc.data())).toList(),
    );
  }

  /// FR-NOTIF-02: Sonuçlar yayınlandığında katılımcıları ve kazananları bilgilendirir.
  Future<void> notifyResults(Edition edition) async {
    final awards = await getAwards(edition.id);
    final snapshot =
        await _submissions.where('editionId', isEqualTo: edition.id).get();
    final participants = snapshot.docs
        .map((doc) => Submission.fromMap(doc.id, doc.data()))
        .where(
          (submission) =>
              submission.status == SubmissionStatus.shortlisted ||
              submission.status == SubmissionStatus.rejected,
        )
        .toList();

    final owners = participants.map((submission) => submission.ownerId).toSet();
    for (final ownerId in owners) {
      await _notifications.send(
        userId: ownerId,
        type: AppNotification.typeResult,
        title: 'Sonuçlar açıklandı',
        message: '${edition.title} sonuçları ve ödülleri yayınlandı.',
      );
    }

    for (final award in awards.where((item) => item.hasWinner)) {
      final winner = participants
          .where((submission) => submission.id == award.winnerSubmissionId)
          .firstOrNull;
      if (winner == null) continue;
      await _notifications.send(
        userId: winner.ownerId,
        type: AppNotification.typeResult,
        title: 'Tebrikler!',
        message: '"${winner.filmTitle}" ${edition.title} – '
            '${award.name} ödülünü kazandı.',
      );
    }
  }

  // ---------- Kurallar (birim testleriyle doğrulanır) ----------

  static List<RankingEntry> buildRanking(
    List<Submission> submissions,
    List<Score> scores,
  ) {
    final entries = submissions.map((submission) {
      final related =
          scores.where((score) => score.submissionId == submission.id).toList();
      final average = related.isEmpty
          ? 0.0
          : related.map((score) => score.average).reduce((a, b) => a + b) /
              related.length;
      return RankingEntry(
        submission: submission,
        average: average,
        juryCount: related.length,
      );
    }).toList();
    entries.sort((a, b) => b.average.compareTo(a.average));
    return entries;
  }

  /// BR-11. Hata yoksa null döner.
  static String? validateWinner(Award award, Submission winner) {
    if (winner.status != SubmissionStatus.shortlisted) {
      return 'Ödül yalnızca seçkideki bir filme verilebilir.';
    }
    if (winner.editionId != award.editionId) {
      return 'Film bu döneme ait değil.';
    }
    if (award.categoryId != null && award.categoryId != winner.categoryId) {
      return 'Film, ödülün kategorisinde değil.';
    }
    return null;
  }

  static bool canEditAwards(Edition edition) {
    return edition.status != EditionStatus.completed &&
        edition.status != EditionStatus.draft;
  }
}