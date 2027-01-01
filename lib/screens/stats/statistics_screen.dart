import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/roles.dart';
import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../models/system_models.dart';
import '../../models/user_models.dart';
import '../../services/festival_service.dart';
import '../../services/session_service.dart';
import '../../services/stats_service.dart';
import '../../widgets/state_views.dart';

/// S28 — İstatistikler (FR-STAT-01, FR-STAT-02).
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late final FestivalService _festivalService = FestivalService();
  late final StatsService _service = StatsService();
  final SessionService _session = SessionService.instance;

  List<Edition> _editions = [];
  Edition? _edition;
  EditionData? _data;
  List<AppUser> _users = [];
  List<AuditLog> _auditLogs = [];
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  bool get _canViewAudit => _session.can(AppPermissions.auditView);

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Edition? _pickEdition(List<Edition> editions) {
    if (editions.isEmpty) return null;
    final current =
        editions.where((edition) => edition.id == _edition?.id).firstOrNull;
    if (current != null) return current;
    return editions.firstWhere(
      (edition) => edition.status != EditionStatus.draft,
      orElse: () => editions.first,
    );
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final editions = await _festivalService.getEditions(
        includeDrafts: _session.can(AppPermissions.editionManage),
      );
      final selected = _pickEdition(editions);
      final data =
          selected == null ? null : await _service.getEditionData(selected.id);
      final users = await _service.getUsers();
      final logs =
          _canViewAudit ? await _service.getRecentAuditLogs() : <AuditLog>[];
      if (!mounted) return;
      setState(() {
        _editions = editions;
        _edition = selected;
        _data = data;
        _users = users;
        _auditLogs = logs;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'İstatistikler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _changeEdition(String? id) async {
    final edition = _editions.where((item) => item.id == id).firstOrNull;
    if (edition == null) return;
    setState(() {
      _edition = edition;
      _isWorking = true;
    });
    try {
      final data = await _service.getEditionData(edition.id);
      if (!mounted) return;
      setState(() {
        _data = data;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('İstatistikler yüklenemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isWorking = false;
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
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
    final theme = Theme.of(context);
    final data = _data;
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (_editions.isEmpty)
            _section(
              theme,
              title: 'Festival dönemleri',
              icon: Icons.festival_outlined,
              children: const [
                Text(
                  'Henüz festival dönemi yok. Dönem oluşturulunca başvuru ve '
                  'jüri istatistikleri burada görünür.',
                ),
              ],
            )
          else
            DropdownButtonFormField<String>(
              initialValue: _edition?.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Festival dönemi'),
              items: _editions
                  .map(
                    (edition) => DropdownMenuItem(
                      value: edition.id,
                      child: Text(
                        '${edition.title} · ${edition.status.label}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _isWorking ? null : _changeEdition,
            ),
          if (_isWorking)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LinearProgressIndicator(),
            ),
          if (data != null) ...[
            _buildSubmissionSection(theme, data),
            _buildCategorySection(theme, data),
            _buildJurySection(theme, data),
          ],
          _buildUserSection(theme),
          if (_canViewAudit) _buildAuditSection(theme),
        ],
      ),
    );
  }

  Widget _section(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _countRow(ThemeData theme, String label, int count, int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text('$count', style: theme.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: total == 0 ? 0 : count / total,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionSection(ThemeData theme, EditionData data) {
    final total = data.submissions.length;
    final byStatus = StatsService.countByStatus(data.submissions);
    return _section(
      theme,
      title: 'Başvurular',
      icon: Icons.assignment_outlined,
      children: [
        Text('Toplam $total başvuru', style: theme.textTheme.bodySmall),
        if (total == 0)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Bu döneme henüz başvuru yapılmamış.'),
          )
        else
          ...byStatus.entries.map(
            (entry) => _countRow(theme, entry.key.label, entry.value, total),
          ),
      ],
    );
  }

  Widget _buildCategorySection(ThemeData theme, EditionData data) {
    final byCategory = StatsService.countByCategory(data.submissions);
    final total = byCategory.values.fold<int>(0, (sum, value) => sum + value);
    return _section(
      theme,
      title: 'Kategorilere göre başvurular',
      icon: Icons.category_outlined,
      children: [
        Text('Taslaklar hariç', style: theme.textTheme.bodySmall),
        if (byCategory.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Gönderilmiş başvuru yok.'),
          )
        else
          ...byCategory.entries.map(
            (entry) => _countRow(theme, entry.key, entry.value, total),
          ),
      ],
    );
  }

  Widget _buildJurySection(ThemeData theme, EditionData data) {
    final progress = StatsService.juryProgress(
      assignments: data.assignments,
      submissions: data.submissions,
      scores: data.scores,
    );
    final expected = progress.fold<int>(0, (sum, item) => sum + item.total);
    final scored = progress.fold<int>(0, (sum, item) => sum + item.scored);
    return _section(
      theme,
      title: 'Jüri puanlama ilerlemesi',
      icon: Icons.star_outline,
      children: [
        if (progress.isEmpty)
          const Text('Bu döneme jüri ataması yapılmamış.')
        else ...[
          Text(
            'Toplam $scored / $expected değerlendirme tamamlandı',
            style: theme.textTheme.bodySmall,
          ),
          for (final item in progress) _buildProgressRow(theme, item),
        ],
      ],
    );
  }

  Widget _buildProgressRow(ThemeData theme, JuryProgress item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('${item.juryName} · ${item.categoryName}')),
              if (item.isDone)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.check_circle,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
              Text(
                '${item.scored} / ${item.total}',
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: item.ratio,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildUserSection(ThemeData theme) {
    final counts = StatsService.countByRole(_users);
    final passive = _users.where((user) => !user.isActive).length;
    return _section(
      theme,
      title: 'Rollere göre kullanıcılar',
      icon: Icons.people_outline,
      children: [
        Text(
          'Toplam ${_users.length} kullanıcı · $passive pasif',
          style: theme.textTheme.bodySmall,
        ),
        for (final role in AppRoles.all)
          _countRow(theme, AppRoles.label(role), counts[role] ?? 0, _users.length),
      ],
    );
  }

  Widget _buildAuditSection(ThemeData theme) {
    return _section(
      theme,
      title: 'Son denetim kayıtları',
      icon: Icons.history,
      children: [
        if (_auditLogs.isEmpty)
          const Text('Henüz denetim kaydı yok.')
        else
          ..._auditLogs.map(
            (log) => ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.history),
              title: Text(StatsService.auditActionLabel(log.action)),
              subtitle: Text(
                '${log.details}\n${log.actorName} · ${formatDateTime(log.createdAt)}',
              ),
              isThreeLine: true,
            ),
          ),
      ],
    );
  }
}