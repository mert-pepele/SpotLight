import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/collections.dart';
import '../core/constants/roles.dart';
import '../core/utils/app_exception.dart';
import '../models/user_models.dart';
import 'session_service.dart';

/// Kayıt, giriş, çıkış ve şifre sıfırlama işlemleri. Bkz. FR-AUTH-01 – 06
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final SessionService _session = SessionService.instance;

  String? get currentUid => _auth.currentUser?.uid;

  /// FR-AUTH-02, FR-AUTH-06
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      return await _loadActiveUser(credential.user!.uid);
    } on FirebaseAuthException catch (error) {
      throw AppException(_messageFor(error.code));
    }
  }

  /// FR-AUTH-04: Açılışta var olan oturumu yükler. Oturum yoksa null döner.
  Future<AppUser?> restoreSession() async {
    final uid = currentUid;
    if (uid == null) return null;
    return _loadActiveUser(uid);
  }

  /// FR-AUTH-01, BR-01
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!AppRoles.selfRegister.contains(role)) {
      throw const AppException('Bu rol kayıt sırasında seçilemez.');
    }
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final uid = credential.user!.uid;
      final user = AppUser(
        id: uid,
        fullName: fullName.trim(),
        email: normalizedEmail,
        role: role,
        isActive: true,
      );
      await _firestore.collection(Collections.users).doc(uid).set({
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return await _loadActiveUser(uid);
    } on FirebaseAuthException catch (error) {
      throw AppException(_messageFor(error.code));
    }
  }

  /// FR-AUTH-05
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
    } on FirebaseAuthException catch (error) {
      throw AppException(_messageFor(error.code));
    }
  }

  /// FR-AUTH-03
  Future<void> signOut() async {
    await _auth.signOut();
    _session.clear();
  }

  /// BR-02: Pasif kullanıcının oturumu kapatılır.
  Future<AppUser> _loadActiveUser(String uid) async {
    final user = await _session.load(uid);
    if (!user.isActive) {
      await signOut();
      throw const AppException(
        'Hesabınız pasif durumda. Yöneticiyle iletişime geçin.',
      );
    }
    return user;
  }

  String _messageFor(String code) {
    return switch (code) {
      'invalid-email' => 'E-posta adresi geçersiz.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        'E-posta veya şifre hatalı.',
      'user-disabled' => 'Bu hesap devre dışı bırakılmış.',
      'email-already-in-use' => 'Bu e-posta ile zaten bir hesap var.',
      'weak-password' => 'Şifre çok zayıf. En az 6 karakter kullanın.',
      'too-many-requests' =>
        'Çok fazla deneme yapıldı. Biraz sonra tekrar deneyin.',
      'network-request-failed' => 'İnternet bağlantısı yok.',
      _ => 'Beklenmeyen bir hata oluştu ($code).',
    };
  }
}