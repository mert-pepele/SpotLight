import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/roles.dart';
import '../core/utils/app_exception.dart';
import '../models/system_models.dart';
import '../models/user_models.dart';
import 'audit_service.dart';
import 'discover_service.dart';
import 'notification_service.dart';

/// Profil, ayarlar ve kullanıcı yönetimi. Bkz. FR-USER-01 – 05
class UserService {
  UserService({
    FirebaseFirestore? firestore,
    AuditService? auditService,
    NotificationService? notificationService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _audit = auditService ?? AuditService(),
        _notifications = notificationService ?? NotificationService();

  final FirebaseFirestore _firestore;
  final AuditService _audit;
  final NotificationService _notifications;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection(Collections.users).doc(uid);

  // ---------- Profil ve ayarlar ----------

  /// FR-USER-01
  Future<void> updateProfile(AppUser user) {
    return _doc(user.id).update({
      'fullName': user.fullName,
      'city': user.city,
      'bio': user.bio,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// FR-USER-02
  Future<void> updateSettings(AppUser user) {
    return _doc(user.id).update({
      'notificationsEnabled': user.notificationsEnabled,
      'darkMode': user.darkMode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------- Kullanıcı yönetimi (Admin) ----------

  /// FR-USER-03
  Future<List<AppUser>> getAllUsers() async {
    final snapshot = await _firestore.collection(Collections.users).get();
    final items = snapshot.docs
        .map((doc) => AppUser.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.fullName.compareTo(b.fullName));
    return items;
  }

  /// FR-USER-04, BR-13
  Future<void> changeRole({
    required AppUser actor,
    required AppUser target,
    required String newRole,
  }) async {
    final error = validateRoleChange(
      actorId: actor.id,
      target: target,
      newRole: newRole,
    );
    if (error != null) throw AppException(error);
    await _doc(target.id).update({
      'role': newRole,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(
      action: AuditLog.actionRoleChanged,
      targetCollection: Collections.users,
      targetId: target.id,
      details: '${target.fullName}: ${AppRoles.label(target.role)} → '
          '${AppRoles.label(newRole)}',
    );
    await _notifications.send(
      userId: target.id,
      type: AppNotification.typeRole,
      title: 'Rolün güncellendi',
      message: 'Yeni rolün: ${AppRoles.label(newRole)}. '
          'Değişiklik bir sonraki girişinde geçerli olur.',
    );
  }

  /// FR-USER-05, BR-02, BR-13
  Future<void> setActive({
    required AppUser actor,
    required AppUser target,
    required bool isActive,
  }) async {
    if (actor.id == target.id) {
      throw const AppException('Kendi hesabını pasif yapamazsın.');
    }
    await _doc(target.id).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (!isActive) {
      await _audit.log(
        action: AuditLog.actionUserDeactivated,
        targetCollection: Collections.users,
        targetId: target.id,
        details: '${target.fullName} pasif yapıldı',
      );
    }
  }

  // ---------- Kurallar (birim testleriyle doğrulanır) ----------

  static String? validateRoleChange({
    required String actorId,
    required AppUser target,
    required String newRole,
  }) {
    if (actorId == target.id) return 'Kendi rolünü değiştiremezsin.';
    if (!AppRoles.all.contains(newRole)) return 'Geçersiz rol.';
    if (target.role == newRole) return 'Kullanıcı zaten bu rolde.';
    return null;
  }

  static List<AppUser> filterUsers(
    List<AppUser> users, {
    String query = '',
    String? role,
  }) {
    final normalizedQuery = DiscoverService.normalize(query);
    return users.where((user) {
      if (normalizedQuery.isNotEmpty &&
          !DiscoverService.normalize(user.fullName).contains(normalizedQuery) &&
          !DiscoverService.normalize(user.email).contains(normalizedQuery)) {
        return false;
      }
      if (role != null && user.role != role) return false;
      return true;
    }).toList();
  }
}