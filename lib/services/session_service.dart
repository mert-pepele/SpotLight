import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/theme/app_theme.dart';
import '../models/user_models.dart';

/// Giriş yapan kullanıcının bilgilerini, rolünü ve yetkilerini tutar.
/// Arayüzde menü ve butonları göstermek içindir; asıl kontrol Security Rules'tadır.
class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();

  AppUser? _user;
  Role? _role;

  AppUser? get user => _user;
  Role? get role => _role;
  bool get isSignedIn => _user != null;

  bool can(String permission) => _role?.hasPermission(permission) ?? false;

  bool hasRole(String roleCode) => _user?.role == roleCode;

  /// Kullanıcı kaydını ve rolünü Firestore'dan yükler, tema tercihini uygular.
  Future<AppUser> load(String uid) async {
    final firestore = FirebaseFirestore.instance;

    final userDoc =
        await firestore.collection(Collections.users).doc(uid).get();
    final userData = userDoc.data();
    if (userData == null) {
      throw Exception('Kullanıcı kaydı bulunamadı.');
    }
    final user = AppUser.fromMap(userDoc.id, userData);

    final roleDoc =
        await firestore.collection(Collections.roles).doc(user.role).get();
    final roleData = roleDoc.data();

    _user = user;
    _role = roleData == null ? null : Role.fromMap(roleDoc.id, roleData);
    AppTheme.applyUserPreference(user.darkMode);
    return user;
  }

  void updateUser(AppUser user) {
    _user = user;
  }

  void clear() {
    _user = null;
    _role = null;
    AppTheme.applyUserPreference(false);
  }
}