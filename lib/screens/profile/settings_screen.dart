import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/session_service.dart';
import '../../services/user_service.dart';
import '../auth/login_screen.dart';

/// S06 — Ayarlar (FR-USER-02, FR-AUTH-03, FR-AUTH-05).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SessionService _session = SessionService.instance;
  late final UserService _userService = UserService();
  late final AuthService _authService = AuthService();
  bool _isSaving = false;

  Future<void> _updateSettings({bool? notificationsEnabled, bool? darkMode}) async {
    final user = _session.user;
    if (user == null) return;
    final updated = user.copyWith(
      notificationsEnabled: notificationsEnabled,
      darkMode: darkMode,
    );
    setState(() {
      _isSaving = true;
      _session.updateUser(updated);
    });
    AppTheme.applyUserPreference(updated.darkMode);
    try {
      await _userService.updateSettings(updated);
    } on Exception catch (error) {
      _session.updateUser(user);
      AppTheme.applyUserPreference(user.darkMode);
      if (!mounted) return;
      _showMessage('Ayar kaydedilemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _session.user?.email;
    if (email == null) return;
    try {
      await _authService.sendPasswordReset(email);
      if (!mounted) return;
      _showMessage('Şifre değiştirme bağlantısı $email adresine gönderildi.');
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(title, style: Theme.of(context).textTheme.labelLarge),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = _session.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          if (_isSaving) const LinearProgressIndicator(),
          _sectionTitle('Tercihler'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Bildirimler'),
            subtitle: const Text('Uygulama içi bildirimleri göster'),
            value: user?.notificationsEnabled ?? true,
            onChanged: _isSaving || user == null
                ? null
                : (value) => _updateSettings(notificationsEnabled: value),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Koyu tema'),
            value: user?.darkMode ?? false,
            onChanged: _isSaving || user == null
                ? null
                : (value) => _updateSettings(darkMode: value),
          ),
          _sectionTitle('Hesap'),
          ListTile(
            leading: const Icon(Icons.lock_reset_outlined),
            title: const Text('Şifre değiştir'),
            subtitle: const Text('E-postana şifre değiştirme bağlantısı gönderilir'),
            onTap: _sendPasswordReset,
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Hakkında'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'SpotLight',
              applicationVersion: '1.0.0',
              children: const [
                Text(
                  'Kısa film festivali yönetim uygulaması. '
                  'Prompt Driven Development (PDD) yaklaşımıyla geliştirilmiştir.',
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              'Çıkış yap',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: _signOut,
          ),
        ],
      ),
    );
  }
}