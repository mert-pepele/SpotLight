import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/statuses.dart';
import '../../models/festival_models.dart';
import '../../models/jury_models.dart';
import '../../services/award_service.dart';
import '../../services/festival_service.dart';
import '../../services/session_service.dart';
import '../../widgets/award_dialogs.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

/// S21 — Ödül yönetimi ve sonuçlar (FR-AWD-01 – 03).
class AwardManagementScreen extends StatefulWidget {
  const AwardManagementScreen({super.key});

  @override
  State<AwardManagementScreen> createState() => _AwardManagementScreenState();
}

class _AwardManagementScreenState extends State<AwardManagementScreen> {
  late final FestivalService _festivalService = FestivalService();
  late final AwardService _service = AwardService();
  final SessionService _session = SessionService.instance;

  List<Edition> _editions = [];
  Edition? _edition;
  List<FilmCategory> _categories = [];
  List<Award> _awards = [];
  List<RankingEntry> _ranking = [];
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Edition? _pickEdition(List<Edition> editions) {
    if (editions.isEmpty) return null;
    final currentId = _edition?.id;
    final current =
        editions.where((edition) => edition.id == currentId).firstOrNull;
    if (current != null) return current;
    return editions.firstWhere(
      (edition) => edition.status == EditionStatus.judging,
      orElse: () => editions.first,
    );
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final all = await _festivalService.getEditions(
        includeDrafts: _session.can(AppPermissions.editionManage),
      );
      final editions =
          all.where((edition) => edition.status != EditionStatus.draft).toList();
      final selected = _pickEdition(editions);
      if (!mounted) return;
      setState(() {
        _editions = editions;
        _edition = selected;
      });
      if (selected != null) await _loadEditionData(selected);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Veriler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadEditionData(Edition edition) async {
    final categories = await _festivalService.getCategories(edition.id);
    final awards = await _service.getAwards(edition.id);
    final ranking = await _service.getRanking(edition.id);
    if (!mounted) return;
    setState(() {
      _categories = categories;
      _awards = awards;
      _ranking = ranking;
    });
  }

  Future<void> _changeEdition(Edition? edition) async {
    if (edition == null) return;
    setState(() {
      _edition = edition;
    });
    await _runAction(() => _loadEditionData(edition));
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

  String _categoryName(String? categoryId) {
    if (categoryId == null) return 'Genel';
    return _categories
            .where((category) => category.id == categoryId)
            .firstOrNull
            ?.name ??
        'Kategori';
  }

  Future<void> _editAward({Award? award}) async {
    final edition = _edition;
    if (edition == null) return;
    final result = await showAwardEditorDialog(
      context,
      editionId: edition.id,
      categories: _categories,
      award: award,
    );
    if (result == null || !mounted) return;
    await _runAction(
      () async {
        await _service.saveAward(result);
        await _loadEditionData(edition);
      },
      successMessage: award == null ? 'Ödül eklendi.' : 'Ödül güncellendi.',
    );
  }

  Future<void> _chooseWinner(Award award) async {
    final edition = _edition;
    if (edition == null) return;
    final candidates = _ranking
        .where(
          (entry) =>
              award.categoryId == null ||
              entry.submission.categoryId == award.categoryId,
        )
        .toList();
    if (candidates.isEmpty) {
      _showMessage('Bu ödül için seçkide film yok.');
      return;
    }
    final selected = await showDialog<RankingEntry>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${award.name} – kazanan'),
        children: candidates
            .map(
              (entry) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, entry),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(entry.submission.filmTitle),
                  subtitle: Text(
                    '${entry.submission.categoryName} · '
                    'Ortalama ${entry.average.toStringAsFixed(2)} '
                    '(${entry.juryCount} jüri)',
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null || !mounted) return;
    await _runAction(
      () async {
        await _service.setWinner(award, selected.submission);
        await _loadEditionData(edition);
      },
      successMessage: 'Kazanan seçildi: ${selected.submission.filmTitle}',
    );
  }

  Future<void> _deleteAward(Award award) async {
    final edition = _edition;
    if (edition == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Ödül silinsin mi?',
      message: '"${award.name}" ödülü silinecek.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _service.deleteAward(award);
        await _loadEditionData(edition);
      },
      successMessage: 'Ödül silindi.',
    );
  }

  Future<void> _publishResults() async {
    final edition = _edition;
    if (edition == null) return;
    final missing = _awards.where((award) => !award.hasWinner).length;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sonuçlar yayınlansın mı?',
      message: '${missing > 0 ? '$missing ödülün kazananı seçilmedi. ' : ''}'
          'Dönem "Tamamlandı" olacak, ödüller herkese açılacak ve '
          'katılımcılara bildirim gönderilecek. Bu işlem geri alınamaz.',
      confirmLabel: 'Yayınla',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _festivalService.advanceStatus(edition);
        await _loadAll();
      },
      successMessage: 'Sonuçlar yayınlandı.',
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
        title: const Text('Ödül Yönetimi'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading || _isWorking ? null : _loadAll,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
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
        icon: Icons.emoji_events_outlined,
        message: 'Ödül verilebilecek bir dönem yok.',
      );
    }
    final theme = Theme.of(context);
    final editable = AwardService.canEditAwards(edition);

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<Edition>(
            initialValue: edition,
            decoration: const InputDecoration(labelText: 'Dönem'),
            items: _editions
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text('${item.title} (${item.status.label})'),
                  ),
                )
                .toList(),
            onChanged: _isWorking ? null : _changeEdition,
          ),
          if (_isWorking) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          if (edition.status == EditionStatus.judging)
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Kazananları seçtikten sonra sonuçları yayınlayarak '
                      'dönemi tamamlayabilirsin.',
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _isWorking ? null : _publishResults,
                      icon: const Icon(Icons.campaign_outlined),
                      label: const Text('Sonuçları yayınla'),
                    ),
                  ],
                ),
              ),
            )
          else if (edition.status == EditionStatus.completed)
            const Card(
              child: ListTile(
                leading: Icon(Icons.verified_outlined),
                title: Text('Sonuçlar yayınlandı'),
                subtitle: Text('Ödüller artık herkese açık ve değiştirilemez.'),
              ),
            ),
          const SizedBox(height: 16),
          Text('Puan sıralaması', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_ranking.isEmpty)
            const Text('Bu dönemde seçki filmi yok.')
          else
            ..._categories.map((category) => _buildRankingCard(category, theme)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text('Ödüller', style: theme.textTheme.titleMedium)),
              if (editable)
                TextButton.icon(
                  onPressed: _isWorking ? null : () => _editAward(),
                  icon: const Icon(Icons.add),
                  label: const Text('Ödül ekle'),
                ),
            ],
          ),
          if (_awards.isEmpty)
            const Text('Henüz ödül tanımlanmadı.')
          else
            ..._awards.map((award) => _buildAwardTile(award, editable)),
        ],
      ),
    );
  }

  Widget _buildRankingCard(FilmCategory category, ThemeData theme) {
    final entries = _ranking
        .where((entry) => entry.submission.categoryId == category.id)
        .toList();
    if (entries.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(category.name, style: theme.textTheme.titleSmall),
            ),
            for (var i = 0; i < entries.length; i++)
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(entries[i].submission.filmTitle),
                subtitle: Text('${entries[i].juryCount} jüri puanı'),
                trailing: Text(
                  entries[i].juryCount == 0
                      ? '-'
                      : entries[i].average.toStringAsFixed(2),
                  style: theme.textTheme.titleMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAwardTile(Award award, bool editable) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.emoji_events_outlined),
        title: Text('${award.name} · ${_categoryName(award.categoryId)}'),
        subtitle: Text(
          award.hasWinner
              ? 'Kazanan: ${award.winnerFilmTitle}'
              : 'Kazanan seçilmedi',
        ),
        trailing: award.hasWinner
            ? StatusChip(label: 'Seçildi', color: Colors.green.shade700)
            : null,
        onTap: editable && !_isWorking
            ? () => _showAwardActions(award)
            : null,
      ),
    );
  }

  Future<void> _showAwardActions(Award award) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: const Text('Kazananı seç'),
              onTap: () => Navigator.pop(context, 'winner'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Düzenle'),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Sil'),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'winner':
        await _chooseWinner(award);
      case 'edit':
        await _editAward(award: award);
      case 'delete':
        await _deleteAward(award);
    }
  }
}