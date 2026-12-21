import 'package:flutter/material.dart';

import '../services/health_service.dart';

/// PDD-004: Firebase bağlantısını doğrulayan geçici ekran.
/// PDD-006'da açılış ekranı (S01) ile değiştirilecektir.
class FirebaseCheckScreen extends StatefulWidget {
  const FirebaseCheckScreen({super.key, required this.service});

  final HealthService service;

  @override
  State<FirebaseCheckScreen> createState() => _FirebaseCheckScreenState();
}

class _FirebaseCheckScreenState extends State<FirebaseCheckScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  int _roleCount = 0;
  bool _rulesActive = false;

  @override
  void initState() {
    super.initState();
    _runCheck();
  }

  Future<void> _runCheck() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final roleCount = await widget.service.countRoles();
      final rulesActive = await widget.service.isUsersCollectionProtected();
      if (!mounted) return;
      setState(() {
        _roleCount = roleCount;
        _rulesActive = rulesActive;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Firebase bağlantısı kurulamadı: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SpotLight')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildContent(Theme.of(context)),
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    if (_errorMessage != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 12),
          Text(_errorMessage!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _runCheck,
            child: const Text('Tekrar dene'),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 48,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text('Firebase bağlantısı başarılı', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('roles koleksiyonunda $_roleCount kayıt var.'),
        const SizedBox(height: 4),
        Text(
          _rulesActive
              ? 'Güvenlik kuralları aktif: users koleksiyonu girişsiz okunamıyor.'
              : 'UYARI: users koleksiyonu girişsiz okunabiliyor!',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}