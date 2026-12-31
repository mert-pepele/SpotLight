import 'package:flutter/material.dart';

import '../../core/constants/roles.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/seed_service.dart';
import '../../services/session_service.dart';
import '../../widgets/state_views.dart';
import '../auth/login_screen.dart';
import 'app_menu.dart';

/// S04 — Ana sayfa: role göre menü, hızlı erişim kartları ve bildirim rozeti.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SessionService _session = SessionService.instance;
  late final NotificationService _notificationService = NotificationService();
  bool _isSeeding = false;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    final uid = _session.user?.id;
    if (uid == null) return;
    try {
      final count = await _notificationService.getUnreadCount(uid);
      if (!mounted) return;
      setState(() {
        _unreadCount = count;
      });
    } on Exception {
      // Rozet yalnızca bilgi amaçlıdır; hata ana sayfayı engellemez.
    }
  }

  Future<void> _open(AppMenuItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: item.buildScreen),
    );
    if (!mounted) return;
    setState(() {});
    _loadUnreadCount();
  }

  void _openFromDrawer(AppMenuItem item) {
    Navigator.of(context).pop();
    _open(item);
  }

  Future<void> _signOut() async {
    await AuthService().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _seedRoles() async {
    setState(() {
      _isSeeding = true;
    });
    try {
      await SeedService().seedRolesAndPermissions();
      await _session.load(_session.user!.id);
      if (!mounted) return;
      _showMessage('Roller ve yetkiler yüklendi.');
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Yükleme başarısız: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSeeding = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _initial(String? name) {
    final text = name?.trim() ?? '';
    return text.isEmpty ? '?' : text.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = visibleMenuItems(_session.can);
    final shortcuts =
        items.where((item) => item.group != MenuGroup.account).toList();
    final needsSeed =
        _session.hasRole(AppRoles.admin) && _session.role == null;
    final showBadge =
        _unreadCount > 0 && (_session.user?.notificationsEnabled ?? true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpotLight'),
        actions: [
          IconButton(
            tooltip: 'Bildirimler',
            onPressed: () => _open(menuItemByTitle('Bildirimler')),
            icon: Badge(
              isLabelVisible: showBadge,
              label: Text('$_unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(items),
      body: RefreshIndicator(
        onRefresh: _loadUnreadCount,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildWelcomeCard(theme),
            if (needsSeed) ...[
              const SizedBox(height: 12),
              _buildSeedCard(theme),
            ],
            const SizedBox(height: 24),
            Text('Hızlı erişim', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (shortcuts.isEmpty)
              const EmptyView(
                icon: Icons.apps_outlined,
                message: 'Rolüne tanımlı bir ekran bulunmuyor.',
              )
            else
              GridView.extent(
                maxCrossAxisExtent: 220,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children:
                    shortcuts.map((item) => _buildShortcut(item, theme)).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(ThemeData theme) {
    final user = _session.user;
    final role = _session.role;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              child: Text(
                _initial(user?.fullName),
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Merhaba, ${user?.fullName ?? ''}',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppRoles.label(user?.role ?? ''),
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                  if (role != null) ...[
                    const SizedBox(height: 4),
                    Text(role.description, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeedCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Roller henüz yüklenmemiş', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text(
              'Menülerin ve yetkilerin çalışması için rolleri ve yetkileri yükleyin.',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isSeeding ? null : _seedRoles,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: Text(
                _isSeeding ? 'Yükleniyor...' : 'Rolleri ve yetkileri yükle',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcut(AppMenuItem item, ThemeData theme) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(item),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(item.icon, size: 32, color: theme.colorScheme.primary),
              Text(
                item.title,
                style: theme.textTheme.titleSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(List<AppMenuItem> items) {
    final user = _session.user;
    final theme = Theme.of(context);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.fullName ?? ''),
            accountEmail: Text(
              '${user?.email ?? ''} · ${AppRoles.label(user?.role ?? '')}',
            ),
            currentAccountPicture: CircleAvatar(
              child: Text(_initial(user?.fullName)),
            ),
          ),
          for (final group in MenuGroup.values)
            if (items.any((item) => item.group == group)) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(group.label, style: theme.textTheme.labelLarge),
              ),
              for (final item in items.where((item) => item.group == group))
                ListTile(
                  leading: Icon(item.icon),
                  title: Text(item.title),
                  onTap: () => _openFromDrawer(item),
                ),
            ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Çıkış yap'),
            onTap: _signOut,
          ),
        ],
      ),
    );
  }
}