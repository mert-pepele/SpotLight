import 'package:flutter/material.dart';

import '../../models/program_models.dart';
import '../../services/favorite_service.dart';
import '../../services/session_service.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/state_views.dart';
import '../film/film_detail_screen.dart';

/// S25 — Favorilerim (FR-DISC-02).
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final FavoriteService _service = FavoriteService();
  final SessionService _session = SessionService.instance;
  List<Favorite> _favorites = [];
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
      final items = await _service.getMyFavorites(uid);
      if (!mounted) return;
      setState(() {
        _favorites = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Favoriler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _remove(Favorite favorite) async {
    final uid = _session.user?.id;
    if (uid == null) return;
    try {
      await _service.remove(userId: uid, filmId: favorite.filmId);
      if (!mounted) return;
      setState(() {
        _favorites.removeWhere((item) => item.id == favorite.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${favorite.filmTitle}" favorilerden çıkarıldı.')),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Favori çıkarılamadı: $error')),
      );
    }
  }

  Future<void> _openFilm(Favorite favorite) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FilmDetailScreen(filmId: favorite.filmId),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorilerim')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_favorites.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_outline,
        message: 'Henüz favori filmin yok. Keşfet ekranında ❤️ ile ekleyebilirsin.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _favorites.length,
        itemBuilder: (context, index) {
          final favorite = _favorites[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(8),
              leading: SizedBox(
                width: 48,
                height: 72,
                child: PosterImage(url: favorite.posterUrl, borderRadius: 4),
              ),
              title: Text(favorite.filmTitle),
              onTap: () => _openFilm(favorite),
              trailing: IconButton(
                tooltip: 'Favorilerden çıkar',
                onPressed: () => _remove(favorite),
                icon: Icon(Icons.favorite, color: Colors.red.shade400),
              ),
            ),
          );
        },
      ),
    );
  }
}