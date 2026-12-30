import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../models/film_models.dart';
import '../../models/program_models.dart';
import '../../services/festival_service.dart';
import '../../services/film_service.dart';
import '../../services/program_service.dart';
import '../../services/session_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/program_dialogs.dart';
import '../../widgets/state_views.dart';
import '../film/film_detail_screen.dart';

/// S23 — Gösterim programı (FR-PROG-02, FR-PROG-03, BR-12).
class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  late final FestivalService _festivalService = FestivalService();
  late final ProgramService _service = ProgramService();
  late final FilmService _filmService = FilmService();
  final SessionService _session = SessionService.instance;

  List<Edition> _editions = [];
  Edition? _edition;
  List<Screening> _screenings = [];
  DateTime? _dayFilter;
  String? _venueFilter;
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  bool get _canManage => _session.can(AppPermissions.scheduleManage);

  DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

  List<DateTime> get _days =>
      _screenings.map((item) => _dayOf(item.startTime)).toSet().toList()..sort();

  List<String> get _venueNames =>
      _screenings.map((item) => item.venueName).toSet().toList()..sort();

  List<Screening> get _visibleScreenings => _screenings
      .where((item) => _dayFilter == null || _dayOf(item.startTime) == _dayFilter)
      .where((item) => _venueFilter == null || item.venueName == _venueFilter)
      .toList();

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final editions = await _festivalService.getEditions(includeDrafts: false);
      final currentId = _edition?.id;
      final selected = editions.where((item) => item.id == currentId).firstOrNull ??
          editions.firstOrNull;
      final screenings = selected == null
          ? <Screening>[]
          : await _service.getScreenings(selected.id);
      if (!mounted) return;
      setState(() {
        _editions = editions;
        _edition = selected;
        _screenings = screenings;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Program yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadScreenings(Edition edition) async {
    final items = await _service.getScreenings(edition.id);
    if (!mounted) return;
    setState(() {
      _screenings = items;
    });
  }

  Future<void> _changeEdition(Edition? edition) async {
    if (edition == null) return;
    setState(() {
      _edition = edition;
      _dayFilter = null;
      _venueFilter = null;
    });
    await _runAction(() => _loadScreenings(edition));
  }

  Future<void> _runAction(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    setState(() {
      _isWorking = true;
    });
    try {
      await action();
      if (!mounted) return;
      if (successMessage != null) _showMessage(successMessage);
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isWorking = false;
        });
      }
    }
  }

  Future<void> _edit({Screening? screening}) async {
    final edition = _edition;
    if (edition == null) return;
    setState(() {
      _isWorking = true;
    });
    final films = <Film>[];
    List<Venue> venues = [];
    try {
      final submissions = await _service.getShortlisted(edition.id);
      for (final submission in submissions) {
        films.add(await _filmService.getFilm(submission.filmId));
      }
      venues = await _service.getVenues();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isWorking = false;
      });
      _showMessage('Veriler yüklenemedi: $error');
      return;
    }
    if (!mounted) return;
    setState(() {
      _isWorking = false;
    });
    if (films.isEmpty) {
      _showMessage('Bu dönemde seçki filmi yok.');
      return;
    }
    if (venues.isEmpty) {
      _showMessage('Önce Mekan Yönetimi ekranından bir salon ekleyin.');
      return;
    }
    final result = await showScreeningEditorDialog(
      context,
      edition: edition,
      films: films,
      venues: venues,
      screening: screening,
    );
    if (result == null || !mounted) return;
    await _runAction(
      () async {
        await _service.saveScreening(
          result,
          edition: edition,
          existing: _screenings,
        );
        await _loadScreenings(edition);
      },
      successMessage: screening == null ? 'Gösterim eklendi.' : 'Gösterim güncellendi.',
    );
  }

  Future<void> _delete(Screening screening) async {
    final edition = _edition;
    if (edition == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Gösterim silinsin mi?',
      message: '${formatDateTime(screening.startTime)} – "${screening.filmTitle}" '
          '(${screening.venueName}) programdan çıkarılacak.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _service.deleteScreening(screening);
        await _loadScreenings(edition);
      },
      successMessage: 'Gösterim silindi.',
    );
  }

  void _openFilm(Screening screening) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FilmDetailScreen(filmId: screening.filmId),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gösterim Programı'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading || _isWorking ? null : _loadAll,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: _canManage && _edition != null
          ? FloatingActionButton.extended(
              onPressed: _isWorking ? null : () => _edit(),
              icon: const Icon(Icons.add),
              label: const Text('Gösterim ekle'),
            )
          : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadAll);
    }
    final edition = _edition;
    if (_editions.isEmpty || edition == null) {
      return const EmptyView(
        icon: Icons.event_outlined,
        message: 'Henüz yayınlanmış bir festival dönemi yok.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: DropdownButtonFormField<Edition>(
            initialValue: edition,
            decoration: const InputDecoration(labelText: 'Dönem'),
            items: _editions
                .map(
                  (item) => DropdownMenuItem(value: item, child: Text(item.title)),
                )
                .toList(),
            onChanged: _isWorking ? null : _changeEdition,
          ),
        ),
        _buildChipRow(
          allLabel: 'Tüm günler',
          values: _days,
          selected: _dayFilter,
          labelOf: formatDate,
          onSelected: (value) => setState(() => _dayFilter = value),
        ),
        _buildChipRow(
          allLabel: 'Tüm salonlar',
          values: _venueNames,
          selected: _venueFilter,
          labelOf: (value) => value,
          onSelected: (value) => setState(() => _venueFilter = value),
        ),
        if (_isWorking) const LinearProgressIndicator(),
        Expanded(child: _buildList(edition)),
      ],
    );
  }

  Widget _buildChipRow<T>({
    required String allLabel,
    required List<T> values,
    required T? selected,
    required String Function(T value) labelOf,
    required ValueChanged<T?> onSelected,
  }) {
    if (values.isEmpty) return const SizedBox.shrink();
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
                label: Text(labelOf(value)),
                selected: selected == value,
                onSelected: (_) => onSelected(value),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList(Edition edition) {
    final theme = Theme.of(context);
    final screenings = _visibleScreenings;
    if (screenings.isEmpty) {
      return EmptyView(
        icon: Icons.event_busy_outlined,
        message: _screenings.isEmpty
            ? 'Bu dönem için henüz gösterim planlanmadı.'
            : 'Bu filtrede gösterim yok.',
      );
    }
    final items = <Widget>[];
    DateTime? currentDay;
    for (final screening in screenings) {
      final day = _dayOf(screening.startTime);
      if (day != currentDay) {
        currentDay = day;
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
            child: Text(formatDate(day), style: theme.textTheme.titleMedium),
          ),
        );
      }
      items.add(
        Card(
          child: ListTile(
            leading: SizedBox(
              width: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    formatTime(screening.startTime),
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    formatTime(screening.endTime),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            title: Text(screening.filmTitle),
            subtitle: Text(
              '${screening.venueName} · ${screening.durationMinutes} dk',
            ),
            onTap: () => _openFilm(screening),
            trailing: _canManage
                ? PopupMenuButton<String>(
                    tooltip: 'İşlemler',
                    onSelected: (value) {
                      if (value == 'edit') {
                        _edit(screening: screening);
                      } else {
                        _delete(screening);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                      PopupMenuItem(value: 'delete', child: Text('Sil')),
                    ],
                  )
                : const Icon(Icons.chevron_right),
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _loadScreenings(edition),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
        children: items,
      ),
    );
  }
}