import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/permissions.dart';
import '../core/constants/roles.dart';
import '../core/constants/seed_data.dart';
import '../core/utils/app_exception.dart';
import '../models/system_models.dart';
import '../models/user_models.dart';
import 'audit_service.dart';
import 'seed_service.dart';

/// Bir rolün eklenen ve kaldırılan yetkileri.
typedef PermissionDiff = ({List<String> added, List<String> removed});

/// Rol ve yetki yönetimi. Bkz. FR-ROLE-01 – 04
/// Yetkiler roles/{rol}.permissions dizisinde tutulur; Security Rules'taki can() aynı diziyi okur.
class RoleService {
  RoleService({
    FirebaseFirestore? firestore,
    AuditService? auditService,
    SeedService? seedService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _audit = auditService ?? AuditService(),
        _seed = seedService ?? SeedService();

  final FirebaseFirestore _firestore;
  final AuditService _audit;
  final SeedService _seed;

  /// Admin rolünden kaldırılamayan yetkiler. Kaldırılırsa yönetim ekranları menüden kaybolur.
  static const lockedAdminPermissions = [
    AppPermissions.userManage,
    AppPermissions.roleManage,
  ];

  CollectionReference<Map<String, dynamic>> get _roles =>
      _firestore.collection(Collections.roles);

  /// FR-ROLE-01
  Future<List<Role>> getRoles() async {
    final snapshot = await _roles.get();
    final items = snapshot.docs
        .map((doc) => Role.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  /// Yetki tanımları. Koleksiyon boşsa sabit listeden üretilir.
  Future<List<AppPermission>> getPermissions() async {
    final snapshot =
        await _firestore.collection(Collections.permissions).get();
    final items = snapshot.docs.isEmpty
        ? SeedData.permissions.entries
            .map((entry) => AppPermission.fromMap(entry.key, entry.value))
            .toList()
        : snapshot.docs
            .map((doc) => AppPermission.fromMap(doc.id, doc.data()))
            .toList();
    items.sort((a, b) => _orderIndex(a.id).compareTo(_orderIndex(b.id)));
    return items;
  }

  /// FR-ROLE-02
  Future<void> updatePermissions({
    required Role role,
    required List<String> permissions,
  }) async {
    final error =
        validatePermissions(roleId: role.id, permissions: permissions);
    if (error != null) throw AppException(error);
    final diff = diffPermissions(role.permissions, permissions);
    if (diff.added.isEmpty && diff.removed.isEmpty) {
      throw const AppException('Kaydedilecek bir değişiklik yok.');
    }
    await _roles.doc(role.id).update({
      'permissions': orderPermissions(permissions),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(
      action: AuditLog.actionRolePermissionsChanged,
      targetCollection: Collections.roles,
      targetId: role.id,
      details: describeChange(role.name, diff),
    );
  }

  /// Rolleri ve yetkileri varsayılan matrise döndürür (docs/06 §2).
  Future<void> resetToDefaults() async {
    await _seed.seedRolesAndPermissions();
    await _audit.log(
      action: AuditLog.actionRolesReset,
      targetCollection: Collections.roles,
      targetId: 'all',
      details: 'Roller ve yetkiler varsayılan matrise döndürüldü',
    );
  }

  // ---------- Kurallar (birim testleriyle doğrulanır) ----------

  static String? validatePermissions({
    required String roleId,
    required List<String> permissions,
  }) {
    if (!AppRoles.all.contains(roleId)) return 'Geçersiz rol.';
    final unknown = permissions
        .where((code) => !SeedData.permissions.containsKey(code))
        .toList();
    if (unknown.isNotEmpty) return 'Tanımsız yetki: ${unknown.join(', ')}';
    if (roleId == AppRoles.admin &&
        !lockedAdminPermissions.every(permissions.contains)) {
      return 'Admin rolünden kullanıcı ve rol yönetimi yetkileri kaldırılamaz.';
    }
    return null;
  }

  static PermissionDiff diffPermissions(
    List<String> before,
    List<String> after,
  ) {
    return (
      added: orderPermissions(
        after.where((code) => !before.contains(code)).toList(),
      ),
      removed: orderPermissions(
        before.where((code) => !after.contains(code)).toList(),
      ),
    );
  }

  /// Yetkileri sabit sıraya dizer, tekrarları ve tanımsız kodları atar.
  static List<String> orderPermissions(List<String> codes) {
    return SeedData.permissions.keys.where(codes.contains).toList();
  }

  static String describeChange(String roleName, PermissionDiff diff) {
    final parts = [
      ...diff.added.map((code) => '+$code'),
      ...diff.removed.map((code) => '-$code'),
    ];
    return '$roleName: ${parts.join(', ')}';
  }

  static int _orderIndex(String code) {
    final order = SeedData.permissions.keys.toList();
    final index = order.indexOf(code);
    return index == -1 ? order.length : index;
  }
}