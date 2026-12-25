import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../models/user_models.dart';

/// Kullanıcı profili ve ayarları. Bkz. FR-USER-01, FR-USER-02
class UserService {
  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection(Collections.users).doc(uid);

  Future<void> updateProfile(AppUser user) {
    return _doc(user.id).update({
      'fullName': user.fullName,
      'city': user.city,
      'bio': user.bio,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateSettings(AppUser user) {
    return _doc(user.id).update({
      'notificationsEnabled': user.notificationsEnabled,
      'darkMode': user.darkMode,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}