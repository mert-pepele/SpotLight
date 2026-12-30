import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../models/jury_models.dart';
import '../../services/award_service.dart';
import '../../services/festival_service.dart';
import '../../services/session_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import 'edition_form_screen.dart';

/// S09 — Dönem detayı (FR-FEST-03, FR-FEST-04, FR-FEST-06, FR-AWD-03).
class EditionDetailScreen extends StatefulWidget {
  const EditionDetailScreen({super.key, required this.editionId});

  final String editionId;

  @override
  State<EditionDetailScreen> createState() => _EditionDetailScreenState();
}

class _EditionDetailScreenState extends State<EditionDetailScreen> {
  late final FestivalService _service = FestivalService();
  late final AwardService _awardService = AwardService();
  final SessionService _session = SessionService.instance;
  Edition? _edition;
  List<FilmCategory> _categories = [];
  List<Award> _awards = [];
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  static const _transitionMessages = {
    EditionStatus.open: 'Dönem başvurulara açılacak.',
    EditionStatus.screening: 'Başvurular kapanacak ve ön eleme başlayacak.',
    EditionStatus.judging:
        'Ön eleme bitecek ve jüri değerlendirmesi başlayacak.',
    EditionStatus.completed:
        'Sonuçlar ve ödüller herkese açıklanacak, katılımcılara bildirim gidecek.',
  };

  bool get _canManage => _session.can(AppPermissions.editionManage);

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
      final edition = await _service.getEdition(widget.editionId);
      final categories = await _service.getCategories(widget.editionId);
      final awards = edition.status == EditionStatus.completed
          ? await _awardService.getAwards(widget.editionId)
          : <Award>[];
      if (!mounted) return;
      setState(() {
        _edition = edition;
        _categories = categories;
        _awards = awards;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Dönem yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _isWorking = true;
    });
    try {
      await action();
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

  Future<void> _edit() async {
    final edition = _edition;
    if (edition == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditionFormScreen(edition: edition),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _advance() async {
    final edition = _edition;
    final next = edition?.status.next;
    if (edition == null || next == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Yeni durum: ${next.label}',
      message: '${_transitionMessages[next]} Bu işlem geri alınamaz.',
      confirmLabel: 'İlerlet',
    );
    if (!confirmed || !mounted) return;
    await _runAction(() async {
      await _service.advanceStatus(edition);
      if (!mounted) return;
      _showMessage('Dönem durumu "${next.label}" oldu.');
      await _load();
    });
  }

  Future<void> _delete() async {
    final edition = _edition;
    if (edition == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Dönem silinsin mi?',
      message: '"${edition.title}" ve kategorileri silinecek.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    await _runAction(() async {
      await _service.deleteEdition(edition);
      if (!mounted) return;
      Navigator.of(context).pop();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _categoryName(String? categoryId) {
    if (categoryId == null) return 'Genel';
    return _categories
            .where((category) => category.id == categoryId)
            .firstOrNull
            ?.name ??
        'Kategori';
  }

  @override
  Widget build(BuildContext context) {
    final edition = _edition;
    return Scaffold(
      appBar: AppBar(
        title: Text(edition?.title ?? 'Dönem detayı'),
        actions: [
          if (_canManage && edition != null)
            IconButton(
              tooltip: 'Düzenle',
              onPressed: _isWorking ? null : _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    final edition = _edition;
    if (_errorMessage != null || edition == null) {
      return ErrorView(
        message: _errorMessage ?? 'Dönem bulunamadı.',
        onRetry: _load,
      );
    }
    final theme = Theme.of(context);
    final next = edition.status.next;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_isWorking) const LinearProgressIndicator(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          edition.festivalName,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      StatusChip.edition(edition.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _infoRow(
                    Icons.edit_calendar_outlined,
                    'Başvuru',
                    '${formatDate(edition.submissionStart)} – '
                        '${formatDate(edition.submissionEnd)}',
                  ),
                  _infoRow(
                    Icons.event_outlined,
                    'Festival',
                    '${formatDate(edition.festivalStart)} – '
                        '${formatDate(edition.festivalEnd)}',
                  ),
                ],
              ),
            ),
          ),
          if (edition.isAcceptingSubmissions &&
              _session.can(AppPermissions.submissionOwn)) ...[
            const SizedBox(height: 12),
            Card(
              color: theme.colorScheme.primaryContainer,
              child: const ListTile(
                leading: Icon(Icons.campaign_outlined),
                title: Text('Başvurular açık'),
                subtitle: Text(
                  'Filmlerim ekranından bir film seçerek başvurabilirsin.',
                ),
              ),
            ),
          ],
          if (edition.status == EditionStatus.completed) ...[
            const SizedBox(height: 24),
            Text('Ödüller', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_awards.isEmpty)
              const Text('Bu dönem için ödül açıklanmadı.')
            else
              ..._awards.map(
                (award) => Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.emoji_events,
                      color: Colors.amber.shade700,
                    ),
                    title: Text(award.name),
                    subtitle: Text(
                      '${_categoryName(award.categoryId)} · '
                      '${award.winnerFilmTitle ?? 'Kazanan yok'}',
                    ),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 24),
          Text('Kategoriler', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_categories.isEmpty)
            const Text('Bu döneme henüz kategori eklenmedi.')
          else
            ..._categories.map(
              (category) => Card(
                child: ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(category.name),
                  subtitle: Text(
                    [
                      'En fazla ${category.maxDurationMinutes} dk',
                      if (category.description != null) category.description!,
                    ].join(' · '),
                  ),
                ),
              ),
            ),
          if (_canManage) ...[
            const SizedBox(height: 24),
            if (next != null)
              FilledButton.icon(
                onPressed: _isWorking ? null : _advance,
                icon: const Icon(Icons.arrow_forward),
                label: Text('Durumu ilerlet: ${next.label}'),
              ),
            if (edition.status == EditionStatus.draft) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _isWorking ? null : _delete,
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                label: Text(
                  'Dönemi sil',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}