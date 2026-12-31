import 'package:flutter/material.dart';

import '../../core/constants/roles.dart';
import '../../models/user_models.dart';
import '../../services/session_service.dart';
import '../../services/user_service.dart';
import '../../widgets/state_views.dart';
import '../../widgets/user_dialogs.dart';

/// S26 — Kullanıcı yönetimi (FR-USER-03 – 05, BR-13).
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late final UserService _service = UserService();
  final SessionService _session = SessionService.instance;
  final _searchController = TextEditingController();

  List<AppUser> _users = [];
  String? _roleFilter;
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  List<AppUser> get _visibleUsers => UserService.filterUsers(
        _users,
        query: _searchController.text,
        role: _roleFilter,
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _service.getAllUsers();
      if (!mounted) return;
      setState(() {
        _users = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Kullanıcılar yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _edit(AppUser user) async {
    final actor = _session.user;
    if (actor == null) return;
    if (actor.id == user.id) {
      _showMessage('Kendi rolünü ve hesap durumunu değiştiremezsin (BR-13).');
      return;
    }
    final result = await showUserEditDialog(context, user: user);
    if (result == null || !mounted) return;
    final roleChanged = result.role != user.role;
    final activeChanged = result.isActive != user.isActive;
    if (!roleChanged && !activeChanged) return;

    setState(() {
      _isWorking = true;
    });
    try {
      if (roleChanged) {
        await _service.changeRole(actor: actor, target: user, newRole: result.role);
      }
      if (activeChanged) {
        await _service.setActive(
          actor: actor,
          target: user,
          isActive: result.isActive,
        );
      }
      if (!mounted) return;
      _showMessage('${user.fullName} güncellendi.');
      await _load();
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kullanıcı Yönetimi'),
        actions: [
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
    final theme = Theme.of(context);
    final users = _visibleUsers;
    final myId = _session.user?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Ad veya e-posta ara',
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('Tüm roller'),
                  selected: _roleFilter == null,
                  onSelected: (_) => setState(() => _roleFilter = null),
                ),
              ),
              for (final role in AppRoles.all)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(AppRoles.label(role)),
                    selected: _roleFilter == role,
                    onSelected: (_) => setState(() => _roleFilter = role),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('${users.length} kullanıcı', style: theme.textTheme.bodySmall),
        ),
        if (_isWorking) const LinearProgressIndicator(),
        Expanded(
          child: users.isEmpty
              ? const EmptyView(
                  icon: Icons.person_search_outlined,
                  message: 'Aramana uygun kullanıcı yok.',
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      final isMe = user.id == myId;
                      final initial = user.fullName.isEmpty
                          ? '?'
                          : user.fullName.substring(0, 1).toUpperCase();
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: user.isActive
                                ? null
                                : theme.colorScheme.errorContainer,
                            child: Text(initial),
                          ),
                          title: Text(isMe ? '${user.fullName} (sen)' : user.fullName),
                          subtitle: Text(
                            '${user.email}\n${AppRoles.label(user.role)}'
                            '${user.isActive ? '' : ' · Pasif'}',
                          ),
                          isThreeLine: true,
                          trailing: Icon(
                            isMe ? Icons.lock_outline : Icons.edit_outlined,
                          ),
                          onTap: _isWorking ? null : () => _edit(user),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}