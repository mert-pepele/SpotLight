import 'package:flutter/material.dart';

import '../../core/constants/roles.dart';
import '../../services/auth_service.dart';
import '../../services/seed_service.dart';
import '../../services/session_service.dart';
import '../auth/login_screen.dart';

/// Geçici ana sayfa. Rol bazlı ana sayfa (S04) PDD-008'de yazılacaktır.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SessionService _session = SessionService.instance;
  bool _isSeeding = false;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = _session.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SpotLight'),
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hoş geldin, ${user?.fullName ?? ''}',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Rol: ${AppRoles.label(user?.role ?? '')}'),
              Text('Yetki sayısı: ${_session.role?.permissions.length ?? 0}'),
              const SizedBox(height: 24),
              if (_session.hasRole(AppRoles.admin))
                FilledButton.icon(
                  onPressed: _isSeeding ? null : _seedRoles,
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: Text(
                    _isSeeding ? 'Yükleniyor...' : 'Rolleri ve yetkileri yükle',
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Rol bazlı ana sayfa PDD-008 ile gelecek.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}