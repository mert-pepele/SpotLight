import 'package:flutter/material.dart';

import '../../core/utils/app_exception.dart';
import '../../services/auth_service.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

/// S01 — Açılış ekranı: var olan oturumu kontrol eder (FR-AUTH-04).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthService _authService = AuthService();
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    setState(() {
      _errorMessage = null;
    });
    try {
      final user = await _authService.restoreSession();
      if (!mounted) return;
      _goTo(user == null ? const LoginScreen() : const HomeScreen());
    } on AppException catch (error) {
      if (!mounted) return;
      _goTo(LoginScreen(initialMessage: error.message));
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Oturum kontrol edilemedi: $error';
      });
    }
  }

  void _goTo(Widget screen) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.movie_filter_outlined,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text('SpotLight', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 24),
              if (_errorMessage == null)
                const CircularProgressIndicator()
              else ...[
                Text(_errorMessage!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _checkSession,
                  child: const Text('Tekrar dene'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}