import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/roles.dart';
import '../core/constants/statuses.dart';
import '../models/jury_models.dart';
import '../models/submission_models.dart';
import '../models/system_models.dart';
import '../models/user_models.dart';

/// Bir jüri üyesinin bir kategorideki puanlama ilerlemesi.
class JuryProgress {
  const JuryProgress({
    required this.juryName,
    required this.categoryName,
    required this.scored,
    required this.total,
  });

  final String juryName;
  final String categoryName;
  final int scored;
  final int total;

  double get ratio => total == 0 ? 0 : scored / total;
  bool get isDone => total > 0 && scored >= total;
}

/// Bir dönemin istatistikleri için gereken ham veriler.
typedef EditionData = ({
  List<Submission> submissions,
  List<JuryAssignment> assignments,
  List<Score> scores,
});

/// İstatistikler ve denetim kayıtları. Bkz. FR-STAT-01, FR-STAT-02
class StatsService {
  StatsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<T>> _byEdition<T>(
    String collection,
    String editionId,
    T Function(String id, Map<String, dynamic> map) fromMap,
  ) async {
    final snapshot = await _firestore
        .collection(collection)
        .where('editionId', isEqualTo: editionId)
        .get();
    return snapshot.docs.map((doc) => fromMap(doc.id, doc.data())).toList();
  }

  /// FR-STAT-01: Dönemin başvuruları, jüri atamaları ve puanları.
  Future<EditionData> getEditionData(String editionId) async {
    final submissions = await _byEdition(
      Collections.submissions,
      editionId,
      Submission.fromMap,
    );
    final assignments = await _byEdition(
      Collections.juryAssignments,
      editionId,
      JuryAssignment.fromMap,
    );
    final scores =
        await _byEdition(Collections.scores, editionId, Score.fromMap);
    return (
      submissions: submissions,
      assignments: assignments,
      scores: scores,
    );
  }

  Future<List<AppUser>> getUsers() async {
    final snapshot = await _firestore.collection(Collections.users).get();
    return snapshot.docs
        .map((doc) => AppUser.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// FR-STAT-02: En yeni denetim kayıtları (audit.view).
  Future<List<AuditLog>> getRecentAuditLogs({int limit = 20}) async {
    final snapshot = await _firestore
        .collection(Collections.auditLogs)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => AuditLog.fromMap(doc.id, doc.data()))
        .toList();
  }

  // ---------- Hesaplamalar (birim testleriyle doğrulanır) ----------

  static Map<SubmissionStatus, int> countByStatus(
    List<Submission> submissions,
  ) {
    final counts = {for (final status in SubmissionStatus.values) status: 0};
    for (final submission in submissions) {
      counts[submission.status] = counts[submission.status]! + 1;
    }
    return counts;
  }

  /// Taslaklar hariç, kategori adına göre sıralı.
  static Map<String, int> countByCategory(List<Submission> submissions) {
    final counts = <String, int>{};
    for (final submission in submissions) {
      if (submission.status == SubmissionStatus.draft) continue;
      counts[submission.categoryName] =
          (counts[submission.categoryName] ?? 0) + 1;
    }
    final names = counts.keys.toList()..sort();
    return {for (final name in names) name: counts[name]!};
  }

  /// Her atama için: kategorideki seçki başvurusu sayısı ve jürinin verdiği puan sayısı.
  static List<JuryProgress> juryProgress({
    required List<JuryAssignment> assignments,
    required List<Submission> submissions,
    required List<Score> scores,
  }) {
    final items = assignments.map((assignment) {
      final shortlistedIds = submissions
          .where(
            (submission) =>
                submission.categoryId == assignment.categoryId &&
                submission.status == SubmissionStatus.shortlisted,
          )
          .map((submission) => submission.id)
          .toSet();
      final scored = scores
          .where(
            (score) =>
                score.juryId == assignment.juryId &&
                shortlistedIds.contains(score.submissionId),
          )
          .length;
      return JuryProgress(
        juryName: assignment.juryName,
        categoryName: assignment.categoryName,
        scored: scored,
        total: shortlistedIds.length,
      );
    }).toList();
    items.sort((a, b) {
      final byCategory = a.categoryName.compareTo(b.categoryName);
      return byCategory != 0 ? byCategory : a.juryName.compareTo(b.juryName);
    });
    return items;
  }

  /// FR-ROLE-04: Her role kaç kullanıcı atanmış.
  static Map<String, int> countByRole(List<AppUser> users) {
    final counts = {for (final role in AppRoles.all) role: 0};
    for (final user in users) {
      counts[user.role] = (counts[user.role] ?? 0) + 1;
    }
    return counts;
  }

  static String auditActionLabel(String action) {
    return switch (action) {
      AuditLog.actionRoleChanged => 'Rol değişikliği',
      AuditLog.actionUserDeactivated => 'Kullanıcı pasifleştirildi',
      AuditLog.actionScreeningDecided => 'Ön eleme kararı',
      AuditLog.actionEditionStatusChanged => 'Dönem durumu değişti',
      AuditLog.actionAwardDecided => 'Ödül kararı',
      AuditLog.actionRolePermissionsChanged => 'Rol yetkileri değişti',
      AuditLog.actionRolesReset => 'Roller varsayılana döndü',
      _ => action,
    };
  }
}