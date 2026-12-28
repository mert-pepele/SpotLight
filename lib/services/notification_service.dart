import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../models/system_models.dart';

/// Uygulama içi bildirimler. Bkz. FR-NOTIF-01, FR-NOTIF-02
class NotificationService {
  NotificationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// FR-NOTIF-02: Bir kullanıcı için bildirim oluşturur.
  /// Security Rules gereği başkasına bildirim yalnızca notification.send yetkisiyle oluşturulur.
  Future<void> send({
    required String userId,
    required String title,
    required String message,
    required String type,
  }) async {
    final notification = AppNotification(
      id: '',
      userId: userId,
      title: title,
      message: message,
      type: type,
      isRead: false,
    );
    await _firestore.collection(Collections.notifications).add({
      ...notification.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}