import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/seed_data.dart';

/// Rolleri ve yetkileri veritabanına yükler. Security Rules gereği yalnızca admin çalıştırabilir.
class SeedService {
  SeedService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> seedRolesAndPermissions() async {
    final batch = _firestore.batch();
    SeedData.permissions.forEach((code, data) {
      batch.set(_firestore.collection(Collections.permissions).doc(code), data);
    });
    SeedData.roles.forEach((code, data) {
      batch.set(_firestore.collection(Collections.roles).doc(code), data);
    });
    await batch.commit();
  }
}