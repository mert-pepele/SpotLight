import 'package:flutter/material.dart';

import '../../services/discover_service.dart';
import '../../services/favorite_service.dart';
import '../../services/session_service.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/state_views.dart';
import '../film/film_detail_screen.dart';
import 'favorite_button.dart';

/// S24 — Keşfet: seçki filmlerinde arama ve filtreleme (FR-DISC-01, FR-DISC-02).
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late final DiscoverService _service = DiscoverService();
  late final FavoriteService _favoriteService = FavoriteService();
  final SessionService _session = SessionService.instance;
  final _searchController = TextEditingController();

  List<CatalogItem> _catalog = [];
  Set<String> _favoriteFilmIds = {};
  String? _genre;
  String? _edition;
  String? _category;
  bool _isLoading = true;
  String? _errorMessage;

  List<String> get _genres =>
      _catalog.map((item) => item.film.genre).toSet().toList()..sort();

  List<String> get _editions =>
      _catalog.expand((item) => item.editionTitles).toSet().toList()..sort();

  List<String> get _categories =>
      _catalog.expand((item) => item.categoryNames).toSet().toList()..sort();

  List<CatalogItem> get _results => DiscoverService.filterCatalog(
        _catalog,
        query: _searchController.text,
        genre: _genre,
        edition: _edition,
        category: _category,
      );

  bool get _hasFilters =>
      _searchController.text.isNotEmpty ||
      _genre != null ||
      _edition != null ||
      _category != null;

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
    final uid = _session.user?.id;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final catalog = await _service.getCatalog();
      final favorites = uid == null
          ? <String>{}
          : (await _favoriteService.getMyFavorites(uid))
              .map((item) => item.filmId)
              .toSet();
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _favoriteFilmIds = favorites;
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

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _genre = null;
      _edition = null;
      _category = null;
    });
  }

  Future<void> _openFilm(CatalogItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FilmDetailScreen(filmId: item.film.id),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keşfet')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_catalog.isEmpty) {
      return const EmptyView(
        icon: Icons.explore_outlined,
        message: 'Henüz seçkiye kalan film yok. Ön eleme tamamlandığında '
            'filmler burada listelenir.',
      );
    }
    final results = _results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Film veya yapımcı ara',
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Aramayı temizle',
                      onPressed: () =>
                          setState(() => _searchController.clear()),
                      icon: const Icon(Icons.clear),
                    ),
            ),
          ),
        ),
        _buildChipRow(
          'Tüm türler',
          _genres,
          _genre,
          (value) => setState(() => _genre = value),
        ),
        _buildChipRow(
          'Tüm dönemler',
          _editions,
          _edition,
          (value) => setState(() => _edition = value),
        ),
        _buildChipRow(
          'Tüm kategoriler',
          _categories,
          _category,
          (value) => setState(() => _category = value),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            '${results.length} film',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? EmptyView(
                  icon: Icons.search_off,
                  message: 'Aramana uygun film bulunamadı.',
                  actionLabel: _hasFilters ? 'Filtreleri temizle' : null,
                  onAction: _hasFilters ? _clearFilters : null,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    itemCount: results.length,
                    itemBuilder: (context, index) =>
                        _buildFilmCard(results[index]),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildChipRow(
    String allLabel,
    List<String> values,
    String? selected,
    ValueChanged<String?> onSelected,
  ) {
    if (values.length < 2) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(allLabel),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final value in values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(value),
                selected: selected == value,
                onSelected: (_) => onSelected(value),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilmCard(CatalogItem item) {
    final theme = Theme.of(context);
    final film = item.film;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openFilm(item),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 60,
                height: 90,
                child: PosterImage(url: film.posterUrl, borderRadius: 4),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(film.title, style: theme.textTheme.titleMedium),
                    Text(
                      '${film.genre} · ${film.durationMinutes} dk · ${film.ownerName}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        ...item.editionTitles,
                        ...item.categoryNames,
                      ]
                          .map(
                            (label) => Chip(
                              label: Text(label),
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              FavoriteButton(
                key: ValueKey('fav_${film.id}_${_favoriteFilmIds.contains(film.id)}'),
                film: film,
                initialValue: _favoriteFilmIds.contains(film.id),
                onChanged: (value) => setState(() {
                  if (value) {
                    _favoriteFilmIds.add(film.id);
                  } else {
                    _favoriteFilmIds.remove(film.id);
                  }
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}