import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../models/system_models.dart';

/// Uygulama içi bildirimler. Bkz. FR-NOTIF-01, FR-NOTIF-02
class NotificationService {
  NotificationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(Collections.notifications);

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
    await _notifications.add({
      ...notification.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// FR-NOTIF-01: Kullanıcının bildirimleri, en yeni başta.
  Future<List<AppNotification>> getMyNotifications(String userId) async {
    final snapshot =
        await _notifications.where('userId', isEqualTo: userId).get();
    final items = snapshot.docs
        .map((doc) => AppNotification.fromMap(doc.id, doc.data()))
        .toList();
    final fallback = DateTime(2000);
    items.sort(
      (a, b) => (b.createdAt ?? fallback).compareTo(a.createdAt ?? fallback),
    );
    return items;
  }

  Future<int> getUnreadCount(String userId) async {
    final snapshot = await _notifications
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    return snapshot.size;
  }

  /// Security Rules gereği yalnızca isRead alanı değiştirilir.
  Future<void> markAsRead(AppNotification notification) {
    return _notifications.doc(notification.id).update({'isRead': true});
  }

  Future<void> markAllAsRead(List<AppNotification> items) async {
    final unread = items.where((item) => !item.isRead).toList();
    if (unread.isEmpty) return;
    final batch = _firestore.batch();
    for (final item in unread) {
      batch.update(_notifications.doc(item.id), {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> delete(AppNotification notification) {
    return _notifications.doc(notification.id).delete();
  }
}