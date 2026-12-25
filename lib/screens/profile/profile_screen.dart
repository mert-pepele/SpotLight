import 'package:flutter/material.dart';

import '../../core/constants/roles.dart';
import '../../core/utils/validators.dart';
import '../../services/session_service.dart';
import '../../services/user_service.dart';
import '../../widgets/state_views.dart';

/// S05 — Profil (FR-USER-01).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SessionService _session = SessionService.instance;
  late final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController =
      TextEditingController(text: _session.user?.fullName ?? '');
  late final TextEditingController _cityController =
      TextEditingController(text: _session.user?.city ?? '');
  late final TextEditingController _bioController =
      TextEditingController(text: _session.user?.bio ?? '');

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = _session.user;
    if (user == null || !_formKey.currentState!.validate()) return;
    final updated = user.copyWith(
      fullName: _nameController.text.trim(),
      city: _cityController.text.trim(),
      bio: _bioController.text.trim(),
    );
    setState(() {
      _isSaving = true;
    });
    try {
      await _userService.updateProfile(updated);
      _session.updateUser(updated);
      if (!mounted) return;
      _showMessage('Profil güncellendi.');
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Profil kaydedilemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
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
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: const ErrorView(message: 'Oturum bilgisi bulunamadı.'),
      );
    }

    final initial =
        user.fullName.isEmpty ? '?' : user.fullName.substring(0, 1).toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CircleAvatar(
                    radius: 40,
                    child: Text(initial, style: theme.textTheme.headlineMedium),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.email,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Center(child: Chip(label: Text(AppRoles.label(user.role)))),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ad soyad',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        Validators.requiredText(value, field: 'Ad soyad'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'Şehir',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 4,
                    maxLength: 300,
                    decoration: const InputDecoration(
                      labelText: 'Biyografi',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Kaydet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}