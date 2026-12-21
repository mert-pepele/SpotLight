import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';

/// Firebase bağlantısını ve güvenlik kurallarının çalıştığını doğrular.
class HealthService {
  HealthService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const _timeout = Duration(seconds: 10);
  static const _serverOnly = GetOptions(source: Source.server);

  /// Herkese açık olan roles koleksiyonundaki kayıt sayısını sunucudan okur.
  Future<int> countRoles() async {
    final snapshot = await _firestore
        .collection(Collections.roles)
        .get(_serverOnly)
        .timeout(_timeout);
    return snapshot.size;
  }

  /// Giriş yapmadan users koleksiyonu okunamıyorsa true döner.
  Future<bool> isUsersCollectionProtected() async {
    try {
      await _firestore
          .collection(Collections.users)
          .limit(1)
          .get(_serverOnly)
          .timeout(_timeout);
      return false;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') return true;
      rethrow;
    }
  }
}