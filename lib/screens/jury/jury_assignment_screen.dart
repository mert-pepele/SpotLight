import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/statuses.dart';
import '../../models/festival_models.dart';
import '../../models/jury_models.dart';
import '../../models/user_models.dart';
import '../../services/festival_service.dart';
import '../../services/jury_service.dart';
import '../../services/session_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';

/// S18 — Jüri atama (FR-JURY-01).
class JuryAssignmentScreen extends StatefulWidget {
  const JuryAssignmentScreen({super.key});

  @override
  State<JuryAssignmentScreen> createState() => _JuryAssignmentScreenState();
}

class _JuryAssignmentScreenState extends State<JuryAssignmentScreen> {
  late final FestivalService _festivalService = FestivalService();
  late final JuryService _service = JuryService();
  final SessionService _session = SessionService.instance;

  List<Edition> _editions = [];
  Edition? _edition;
  List<FilmCategory> _categories = [];
  List<JuryAssignment> _assignments = [];
  List<AppUser> _juryMembers = [];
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
      (edition) =>
          edition.status == EditionStatus.screening ||
          edition.status == EditionStatus.judging,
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
      final members = await _service.getJuryMembers();
      final selected = _pickEdition(editions);
      final categories = selected == null
          ? <FilmCategory>[]
          : await _festivalService.getCategories(selected.id);
      final assignments = selected == null
          ? <JuryAssignment>[]
          : await _service.getAssignments(selected.id);
      if (!mounted) return;
      setState(() {
        _editions = editions;
        _juryMembers = members;
        _edition = selected;
        _categories = categories;
        _assignments = assignments;
      });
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

  Future<void> _changeEdition(Edition? edition) async {
    if (edition == null) return;
    setState(() {
      _edition = edition;
      _isWorking = true;
    });
    try {
      final categories = await _festivalService.getCategories(edition.id);
      final assignments = await _service.getAssignments(edition.id);
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _assignments = assignments;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Dönem yüklenemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isWorking = false;
        });
      }
    }
  }

  Future<void> _reloadAssignments() async {
    final edition = _edition;
    if (edition == null) return;
    final assignments = await _service.getAssignments(edition.id);
    if (!mounted) return;
    setState(() {
      _assignments = assignments;
    });
  }

  Future<void> _runAction(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    setState(() {
      _isWorking = true;
    });
    try {
      await action();
      if (!mounted) return;
      _showMessage(successMessage);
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

  Future<void> _addJury(FilmCategory category) async {
    final edition = _edition;
    if (edition == null) return;
    final available = JuryService.availableJury(
      members: _juryMembers,
      assignments: _assignments,
      categoryId: category.id,
    );
    if (available.isEmpty) {
      _showMessage(
        _juryMembers.isEmpty
            ? 'Sistemde jüri rolünde aktif kullanıcı yok.'
            : 'Tüm jüri üyeleri bu kategoriye zaten atanmış.',
      );
      return;
    }
    final selected = await showDialog<AppUser>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${category.name} için jüri seç'),
        children: available
            .map(
              (member) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, member),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(member.fullName),
                  subtitle: Text(member.email),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null || !mounted) return;
    await _runAction(
      () async {
        await _service.assign(
          edition: edition,
          category: category,
          jury: selected,
        );
        await _reloadAssignments();
      },
      successMessage: '${selected.fullName} atandı ve bilgilendirildi.',
    );
  }

  Future<void> _remove(JuryAssignment assignment) async {
    final edition = _edition;
    if (edition == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Atama kaldırılsın mı?',
      message: '${assignment.juryName}, ${assignment.categoryName} '
          'kategorisinden çıkarılacak.',
      confirmLabel: 'Kaldır',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _service.removeAssignment(assignment, edition);
        await _reloadAssignments();
      },
      successMessage: 'Atama kaldırıldı.',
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
        title: const Text('Jüri Atama'),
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
    if (_editions.isEmpty) {
      return const EmptyView(
        icon: Icons.festival_outlined,
        message: 'Henüz dönem yok. Önce Festival Dönemleri ekranından '
            'bir dönem oluşturulmalı.',
      );
    }
    final theme = Theme.of(context);
    final edition = _edition;
    final editable = edition != null && JuryService.canManageAssignments(edition);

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
          const SizedBox(height: 8),
          if (_isWorking) const LinearProgressIndicator(),
          if (_juryMembers.isEmpty)
            Card(
              color: theme.colorScheme.errorContainer,
              child: const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Jüri rolünde aktif kullanıcı yok'),
                subtitle: Text(
                  'Admin, Kullanıcı Yönetimi ekranından bir kullanıcıya '
                  'Jüri rolü verdiğinde burada atanabilir.',
                ),
              ),
            ),
          if (!editable)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Tamamlanmış dönemde atamalar değiştirilemez.'),
            ),
          const SizedBox(height: 8),
          if (_categories.isEmpty)
            const Text('Bu dönemde kategori yok.')
          else
            ..._categories.map(
              (category) => _buildCategoryCard(category, theme, editable),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    FilmCategory category,
    ThemeData theme,
    bool editable,
  ) {
    final assigned = _assignments
        .where((assignment) => assignment.categoryId == category.id)
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(category.name, style: theme.textTheme.titleMedium),
                ),
                Text('${assigned.length} jüri', style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 8),
            if (assigned.isEmpty)
              const Text('Henüz jüri atanmadı.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: assigned
                    .map(
                      (assignment) => InputChip(
                        avatar: const Icon(Icons.person, size: 18),
                        label: Text(assignment.juryName),
                        onDeleted: editable && !_isWorking
                            ? () => _remove(assignment)
                            : null,
                      ),
                    )
                    .toList(),
              ),
            if (editable)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _isWorking ? null : () => _addJury(category),
                  icon: const Icon(Icons.person_add_alt_outlined),
                  label: const Text('Jüri ekle'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}