import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import 'session_service.dart';

/// Kritik işlemleri audit_logs koleksiyonuna yazar (FR-STAT-02).
class AuditService {
  AuditService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> log({
    required String action,
    required String targetCollection,
    required String targetId,
    required String details,
  }) async {
    final user = SessionService.instance.user;
    if (user == null) return;
    await _firestore.collection(Collections.auditLogs).add({
      'actorId': user.id,
      'actorName': user.fullName,
      'action': action,
      'targetCollection': targetCollection,
      'targetId': targetId,
      'details': details,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}