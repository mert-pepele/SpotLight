import '../core/utils/map_utils.dart';

/// notifications koleksiyonu. Flutter'daki Notification sınıfıyla çakışmaması için AppNotification.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.createdAt,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      userId: readString(map, 'userId'),
      title: readString(map, 'title'),
      message: readString(map, 'message'),
      type: readString(map, 'type'),
      isRead: readBool(map, 'isRead'),
      createdAt: readDate(map, 'createdAt'),
    );
  }

  final String id;
  final String userId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  static const typeSubmission = 'submission';
  static const typeJury = 'jury';
  static const typeRole = 'role';
  static const typeResult = 'result';
  static const typeSystem = 'system';

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'isRead': isRead,
    };
  }
}

/// audit_logs koleksiyonu: kritik işlemlerin kaydı.
class AuditLog {
  const AuditLog({
    required this.id,
    required this.actorId,
    required this.actorName,
    required this.action,
    required this.targetCollection,
    required this.targetId,
    required this.details,
    this.createdAt,
  });

  factory AuditLog.fromMap(String id, Map<String, dynamic> map) {
    return AuditLog(
      id: id,
      actorId: readString(map, 'actorId'),
      actorName: readString(map, 'actorName'),
      action: readString(map, 'action'),
      targetCollection: readString(map, 'targetCollection'),
      targetId: readString(map, 'targetId'),
      details: readString(map, 'details'),
      createdAt: readDate(map, 'createdAt'),
    );
  }

  final String id;
  final String actorId;
  final String actorName;
  final String action;
  final String targetCollection;
  final String targetId;
  final String details;
  final DateTime? createdAt;

  static const actionRoleChanged = 'role_changed';
  static const actionUserDeactivated = 'user_deactivated';
  static const actionScreeningDecided = 'screening_decided';
  static const actionEditionStatusChanged = 'edition_status_changed';
  static const actionAwardDecided = 'award_decided';
  static const actionRolePermissionsChanged = 'role_permissions_changed';
  static const actionRolesReset = 'roles_reset';

  Map<String, dynamic> toMap() {
    return {
      'actorId': actorId,
      'actorName': actorName,
      'action': action,
      'targetCollection': targetCollection,
      'targetId': targetId,
      'details': details,
    };
  }
}