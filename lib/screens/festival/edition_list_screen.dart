import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../services/festival_service.dart';
import '../../services/session_service.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import 'edition_detail_screen.dart';
import 'edition_form_screen.dart';
import 'festival_manager_sheet.dart';

/// S08 — Festival dönemleri listesi (FR-FEST-01, FR-FEST-06, BR-14).
class EditionListScreen extends StatefulWidget {
  const EditionListScreen({super.key});

  @override
  State<EditionListScreen> createState() => _EditionListScreenState();
}

class _EditionListScreenState extends State<EditionListScreen> {
  late final FestivalService _service = FestivalService();
  final SessionService _session = SessionService.instance;
  final List<Edition> _editions = [];
  EditionStatus? _filter;
  bool _isLoading = true;
  String? _errorMessage;

  bool get _canManageEditions => _session.can(AppPermissions.editionManage);
  bool get _canManageFestivals => _session.can(AppPermissions.festivalManage);

  List<Edition> get _visibleEditions => _filter == null
      ? _editions
      : _editions.where((edition) => edition.status == _filter).toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items =
          await _service.getEditions(includeDrafts: _canManageEditions);
      if (!mounted) return;
      setState(() {
        _editions
          ..clear()
          ..addAll(items);
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Dönemler yüklenemedi: $error';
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
      MaterialPageRoute<void>(builder: (_) => const EditionFormScreen()),
    );
    if (mounted) _load();
  }

  Future<void> _openDetail(Edition edition) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditionDetailScreen(editionId: edition.id),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Festival Dönemleri'),
        actions: [
          if (_canManageFestivals)
            IconButton(
              tooltip: 'Festivalleri yönet',
              onPressed: () => showFestivalManagerSheet(context),
              icon: const Icon(Icons.business_outlined),
            ),
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: _canManageEditions
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              icon: const Icon(Icons.add),
              label: const Text('Yeni dönem'),
            )
          : null,
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    final statuses = EditionStatus.values
        .where((status) => _canManageEditions || status != EditionStatus.draft);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tümü'),
              selected: _filter == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
          ),
          for (final status in statuses)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(status.label),
                selected: _filter == status,
                onSelected: (_) => setState(() => _filter = status),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    final editions = _visibleEditions;
    if (editions.isEmpty) {
      return EmptyView(
        icon: Icons.festival_outlined,
        message: _canManageEditions
            ? 'Bu filtrede dönem yok. Yeni bir dönem oluşturabilirsin.'
            : 'Şu an görüntülenecek dönem yok.',
        actionLabel: _canManageEditions ? 'Yeni dönem' : null,
        onAction: _canManageEditions ? _openForm : null,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
        itemCount: editions.length,
        itemBuilder: (context, index) {
          final edition = editions[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.festival_outlined),
              title: Text(edition.title),
              subtitle: Text(
                '${edition.festivalName}\n'
                'Festival: ${formatDate(edition.festivalStart)} – '
                '${formatDate(edition.festivalEnd)}',
              ),
              isThreeLine: true,
              trailing: StatusChip.edition(edition.status),
              onTap: () => _openDetail(edition),
            ),
          );
        },
      ),
    );
  }
}