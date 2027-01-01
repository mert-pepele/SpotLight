import 'package:flutter/material.dart';

import '../../core/constants/roles.dart';
import '../../models/user_models.dart';
import '../../services/role_service.dart';
import '../../services/session_service.dart';
import '../../services/stats_service.dart';
import '../../services/user_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';

/// S27 — Rol ve yetki yönetimi (FR-ROLE-01 – 04).
class RoleManagementScreen extends StatefulWidget {
  const RoleManagementScreen({super.key});

  @override
  State<RoleManagementScreen> createState() => _RoleManagementScreenState();
}

class _RoleManagementScreenState extends State<RoleManagementScreen> {
  late final RoleService _service = RoleService();
  late final UserService _userService = UserService();
  final SessionService _session = SessionService.instance;

  List<Role> _roles = [];
  List<AppPermission> _permissions = [];
  Map<String, int> _userCounts = {};
  final Map<String, Set<String>> _drafts = {};
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final roles = await _service.getRoles();
      final permissions = await _service.getPermissions();
      final users = await _userService.getAllUsers();
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _permissions = permissions;
        _userCounts = StatsService.countByRole(users);
        _drafts
          ..clear()
          ..addAll({for (final role in roles) role.id: role.permissions.toSet()});
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Roller yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Set<String> _draftOf(Role role) =>
      _drafts.putIfAbsent(role.id, () => role.permissions.toSet());

  bool _hasChanges(Role role) {
    final diff =
        RoleService.diffPermissions(role.permissions, _draftOf(role).toList());
    return diff.added.isNotEmpty || diff.removed.isNotEmpty;
  }

  bool _isLocked(Role role, String code) =>
      role.id == AppRoles.admin &&
      RoleService.lockedAdminPermissions.contains(code);

  void _toggle(Role role, String code, bool selected) {
    setState(() {
      final draft = _draftOf(role);
      if (selected) {
        draft.add(code);
      } else {
        draft.remove(code);
      }
    });
  }

  void _discard(Role role) {
    setState(() {
      _drafts[role.id] = role.permissions.toSet();
    });
  }

  Future<void> _reloadSession() async {
    final uid = _session.user?.id;
    if (uid != null) await _session.load(uid);
  }

  Future<void> _runAction(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    setState(() {
      _isWorking = true;
    });
    try {
      await action();
      if (!mounted) return;
      if (successMessage != null) _showMessage(successMessage);
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isWorking = false;
        });
      }
    }
  }

  Future<void> _save(Role role) async {
    final permissions = _draftOf(role).toList();
    await _runAction(
      () async {
        await _service.updatePermissions(role: role, permissions: permissions);
        if (_session.user?.role == role.id) await _reloadSession();
        await _load();
      },
      successMessage: '${role.name} rolünün yetkileri güncellendi.',
    );
  }

  Future<void> _resetDefaults() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Varsayılanlara dön',
      message: 'Tüm rollerin yetkileri başlangıç matrisine döndürülecek. '
          'Yaptığın değişiklikler kaybolur.',
      confirmLabel: 'Varsayılanlara dön',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _service.resetToDefaults();
        await _reloadSession();
        await _load();
      },
      successMessage: 'Roller ve yetkiler varsayılana döndürüldü.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rol ve Yetki Yönetimi'),
        actions: [
          IconButton(
            tooltip: 'Varsayılanlara dön',
            onPressed: _isLoading || _isWorking ? null : _resetDefaults,
            icon: const Icon(Icons.restart_alt),
          ),
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading || _isWorking ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_roles.isEmpty) {
      return EmptyView(
        icon: Icons.admin_panel_settings_outlined,
        message: 'Roller henüz yüklenmemiş.',
        actionLabel: 'Varsayılan rolleri yükle',
        onAction: _isWorking ? null : _resetDefaults,
      );
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isWorking) const LinearProgressIndicator(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              children: [
                Card(
                  color: theme.colorScheme.secondaryContainer,
                  child: const ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('Yetkiler merkezi olarak yönetilir'),
                    subtitle: Text(
                      'Değişiklik sunucu kurallarına hemen yansır. Etkilenen '
                      'kullanıcılar menü değişikliğini bir sonraki girişlerinde görür.',
                    ),
                  ),
                ),
                for (final role in _roles) _buildRoleCard(role, theme),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCard(Role role, ThemeData theme) {
    final draft = _draftOf(role);
    final changed = _hasChanges(role);
    final userCount = _userCounts[role.id] ?? 0;
    return Card(
      child: ExpansionTile(
        key: PageStorageKey<String>('role_${role.id}'),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(
          role.id == AppRoles.admin ? Icons.shield_outlined : Icons.badge_outlined,
        ),
        title: Text(role.name),
        subtitle: Text(
          '$userCount kullanıcı · ${draft.length} yetki'
          '${changed ? ' · kaydedilmedi' : ''}',
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(role.description, style: theme.textTheme.bodySmall),
          ),
          for (final permission in _permissions)
            _buildPermissionTile(role, permission, draft),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: changed && !_isWorking ? () => _discard(role) : null,
                  child: const Text('Vazgeç'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: changed && !_isWorking ? () => _save(role) : null,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Kaydet'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTile(
    Role role,
    AppPermission permission,
    Set<String> draft,
  ) {
    final locked = _isLocked(role, permission.id);
    return CheckboxListTile(
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      value: draft.contains(permission.id),
      onChanged: locked || _isWorking
          ? null
          : (value) => _toggle(role, permission.id, value ?? false),
      title: Text(permission.name),
      subtitle: Text(
        locked
            ? '${permission.id} · Admin için kilitli'
            : '${permission.id} · ${permission.description}',
      ),
    );
  }
}