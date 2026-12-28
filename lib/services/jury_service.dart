import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/roles.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../models/festival_models.dart';
import '../models/jury_models.dart';
import '../models/system_models.dart';
import '../models/user_models.dart';
import 'notification_service.dart';
import 'session_service.dart';

/// Jüri atama işlemleri. Bkz. FR-JURY-01
class JuryService {
  JuryService({
    FirebaseFirestore? firestore,
    NotificationService? notificationService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _notifications = notificationService ?? NotificationService();

  final FirebaseFirestore _firestore;
  final NotificationService _notifications;

  CollectionReference<Map<String, dynamic>> get _assignments =>
      _firestore.collection(Collections.juryAssignments);
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(Collections.users);
  CollectionReference<Map<String, dynamic>> get _scores =>
      _firestore.collection(Collections.scores);

  /// Aktif, jüri rolündeki kullanıcılar.
  Future<List<AppUser>> getJuryMembers() async {
    final snapshot =
        await _users.where('role', isEqualTo: AppRoles.jury).get();
    final items = snapshot.docs
        .map((doc) => AppUser.fromMap(doc.id, doc.data()))
        .where((user) => user.isActive)
        .toList();
    items.sort((a, b) => a.fullName.compareTo(b.fullName));
    return items;
  }

  Future<List<JuryAssignment>> getAssignments(String editionId) async {
    final snapshot =
        await _assignments.where('editionId', isEqualTo: editionId).get();
    final items = snapshot.docs
        .map((doc) => JuryAssignment.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.juryName.compareTo(b.juryName));
    return items;
  }

  /// FR-JURY-01, DI-04: Jüriyi kategoriye atar ve bilgilendirir.
  Future<void> assign({
    required Edition edition,
    required FilmCategory category,
    required AppUser jury,
  }) async {
    if (!canManageAssignments(edition)) {
      throw const AppException(
        'Tamamlanmış dönemde jüri ataması değiştirilemez.',
      );
    }
    if (jury.role != AppRoles.jury) {
      throw const AppException('Yalnızca jüri rolündeki kullanıcılar atanabilir.');
    }
    final user = SessionService.instance.user;
    if (user == null) throw const AppException('Oturum bulunamadı.');

    final id = JuryAssignment.buildId(edition.id, category.id, jury.id);
    final ref = _assignments.doc(id);
    final existing = await ref.get();
    if (existing.exists) {
      throw const AppException('Bu jüri üyesi bu kategoriye zaten atanmış.');
    }

    final assignment = JuryAssignment(
      id: id,
      editionId: edition.id,
      categoryId: category.id,
      categoryName: category.name,
      juryId: jury.id,
      juryName: jury.fullName,
      assignedBy: user.id,
    );
    await ref.set({
      ...assignment.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _notifications.send(
      userId: jury.id,
      type: AppNotification.typeJury,
      title: 'Jüri görevlendirmesi',
      message: '${edition.title} – ${category.name} kategorisinde '
          'jüri olarak görevlendirildin.',
    );
  }

  /// Puan vermiş jürinin ataması kaldırılamaz.
  Future<void> removeAssignment(
    JuryAssignment assignment,
    Edition edition,
  ) async {
    if (!canManageAssignments(edition)) {
      throw const AppException(
        'Tamamlanmış dönemde jüri ataması değiştirilemez.',
      );
    }
    final scores = await _scores
        .where('juryId', isEqualTo: assignment.juryId)
        .where('categoryId', isEqualTo: assignment.categoryId)
        .limit(1)
        .get();
    if (scores.docs.isNotEmpty) {
      throw const AppException(
        'Puan vermiş jüri üyesinin ataması kaldırılamaz.',
      );
    }
    await _assignments.doc(assignment.id).delete();
  }

  // ---------- Kurallar (birim testleriyle doğrulanır) ----------

  static bool canManageAssignments(Edition edition) {
    return edition.status != EditionStatus.completed;
  }

  /// Bir kategoriye henüz atanmamış jüri üyeleri.
  static List<AppUser> availableJury({
    required List<AppUser> members,
    required List<JuryAssignment> assignments,
    required String categoryId,
  }) {
    final assigned = assignments
        .where((assignment) => assignment.categoryId == categoryId)
        .map((assignment) => assignment.juryId)
        .toSet();
    return members.where((member) => !assigned.contains(member.id)).toList();
  }
}