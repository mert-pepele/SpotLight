import 'package:flutter/material.dart';

import '../../models/film_models.dart';
import '../../services/film_service.dart';
import '../../services/session_service.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import 'film_detail_screen.dart';
import 'film_form_screen.dart';

/// S11 — Filmlerim (FR-FILM-02, BR-06).
class FilmListScreen extends StatefulWidget {
  const FilmListScreen({super.key});

  @override
  State<FilmListScreen> createState() => _FilmListScreenState();
}

class _FilmListScreenState extends State<FilmListScreen> {
  late final FilmService _service = FilmService();
  final SessionService _session = SessionService.instance;
  final List<Film> _films = [];
  bool _isLoading = true;
  String? _errorMessage;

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
      final items = await _service.getMyFilms(uid);
      if (!mounted) return;
      setState(() {
        _films
          ..clear()
          ..addAll(items);
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Filmler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FilmFormScreen()),
    );
    if (mounted) _load();
  }

  Future<void> _openDetail(Film film) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FilmDetailScreen(filmId: film.id)),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filmlerim'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Yeni film'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_films.isEmpty) {
      return EmptyView(
        icon: Icons.movie_outlined,
        message: 'Henüz film eklemedin. İlk filmini ekleyerek başla.',
        actionLabel: 'Yeni film',
        onAction: _openForm,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        itemCount: _films.length,
        itemBuilder: (context, index) {
          final film = _films[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: SizedBox(
                width: 48,
                height: 72,
                child: PosterImage(url: film.posterUrl, borderRadius: 4),
              ),
              title: Text(film.title),
              subtitle: Text(
                '${film.genre} · ${film.durationMinutes} dk · '
                '${film.productionYear}',
              ),
              trailing: film.isPublic
                  ? StatusChip(label: 'Seçkide', color: Colors.green.shade700)
                  : null,
              onTap: () => _openDetail(film),
            ),
          );
        },
      ),
    );
  }
}