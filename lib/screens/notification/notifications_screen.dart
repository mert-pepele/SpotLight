import 'package:flutter/material.dart';

import '../../core/utils/date_utils.dart';
import '../../models/system_models.dart';
import '../../services/notification_service.dart';
import '../../services/session_service.dart';
import '../../widgets/state_views.dart';

/// S07 — Bildirimler (FR-NOTIF-01).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final NotificationService _service = NotificationService();
  final SessionService _session = SessionService.instance;
  List<AppNotification> _items = [];
  bool _isLoading = true;
  String? _errorMessage;

  int get _unreadCount => _items.where((item) => !item.isRead).length;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final uid = _session.user?.id;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      if (uid == null) throw Exception('Oturum bulunamadı.');
      final items = await _service.getMyNotifications(uid);
      if (!mounted) return;
      setState(() {
        _items = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Bildirimler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  AppNotification _asRead(AppNotification item) {
    return AppNotification(
      id: item.id,
      userId: item.userId,
      title: item.title,
      message: item.message,
      type: item.type,
      isRead: true,
      createdAt: item.createdAt,
    );
  }

  Future<void> _markAsRead(AppNotification item) async {
    if (item.isRead) return;
    try {
      await _service.markAsRead(item);
      if (!mounted) return;
      setState(() {
        _items = _items.map((n) => n.id == item.id ? _asRead(n) : n).toList();
      });
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Güncellenemedi: $error');
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _service.markAllAsRead(_items);
      if (!mounted) return;
      setState(() {
        _items = _items.map(_asRead).toList();
      });
      _showMessage('Tüm bildirimler okundu olarak işaretlendi.');
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Güncellenemedi: $error');
    }
  }

  Future<void> _delete(AppNotification item) async {
    setState(() {
      _items = _items.where((n) => n.id != item.id).toList();
    });
    try {
      await _service.delete(item);
      if (!mounted) return;
      _showMessage('Bildirim silindi.');
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Silinemedi: $error');
      _load();
    }
  }

  IconData _iconFor(String type) {
    return switch (type) {
      AppNotification.typeSubmission => Icons.assignment_outlined,
      AppNotification.typeJury => Icons.star_outline,
      AppNotification.typeRole => Icons.admin_panel_settings_outlined,
      AppNotification.typeResult => Icons.emoji_events_outlined,
      _ => Icons.notifications_outlined,
    };
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          IconButton(
            tooltip: 'Tümünü okundu yap',
            onPressed: _unreadCount == 0 ? null : _markAllAsRead,
            icon: const Icon(Icons.done_all),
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
    final notificationsEnabled = _session.user?.notificationsEnabled ?? true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!notificationsEnabled)
          Card(
            margin: const EdgeInsets.all(12),
            child: const ListTile(
              leading: Icon(Icons.notifications_off_outlined),
              title: Text('Bildirim tercihin kapalı'),
              subtitle: Text(
                'Ana sayfada okunmamış bildirim sayısı gösterilmez. '
                'Bildirimlerini yine buradan görebilirsin.',
              ),
            ),
          ),
        Expanded(
          child: _items.isEmpty
              ? const EmptyView(
                  icon: Icons.notifications_none,
                  message: 'Henüz bildirimin yok.',
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Dismissible(
                        key: ValueKey(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: theme.colorScheme.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          child: Icon(
                            Icons.delete_outline,
                            color: theme.colorScheme.onError,
                          ),
                        ),
                        onDismissed: (_) => _delete(item),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(_iconFor(item.type)),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight:
                                  item.isRead ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${item.message}\n${formatDateTime(item.createdAt)}',
                          ),
                          isThreeLine: true,
                          trailing: item.isRead
                              ? null
                              : Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: theme.colorScheme.primary,
                                ),
                          onTap: () => _markAsRead(item),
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