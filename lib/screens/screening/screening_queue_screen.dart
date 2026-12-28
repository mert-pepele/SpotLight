import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../models/submission_models.dart';
import '../../services/festival_service.dart';
import '../../services/screening_service.dart';
import '../../services/session_service.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import 'screening_review_screen.dart';

/// S16 — Ön eleme kuyruğu (FR-SCR-01).
class ScreeningQueueScreen extends StatefulWidget {
  const ScreeningQueueScreen({super.key});

  @override
  State<ScreeningQueueScreen> createState() => _ScreeningQueueScreenState();
}

class _ScreeningQueueScreenState extends State<ScreeningQueueScreen> {
  late final FestivalService _festivalService = FestivalService();
  late final ScreeningService _service = ScreeningService();
  final SessionService _session = SessionService.instance;

  static const _reviewableStatuses = {
    EditionStatus.screening,
    EditionStatus.judging,
    EditionStatus.completed,
  };

  List<Edition> _editions = [];
  Edition? _edition;
  List<Submission> _submissions = [];
  bool _showPending = true;
  String? _categoryFilter;
  bool _isLoading = true;
  String? _errorMessage;

  bool _isDecided(Submission submission) =>
      submission.status == SubmissionStatus.shortlisted ||
      submission.status == SubmissionStatus.rejected;

  int get _pendingCount => _submissions
      .where((item) => item.status == SubmissionStatus.submitted)
      .length;

  int get _decidedCount => _submissions.where(_isDecided).length;

  List<String> get _categoryNames =>
      _submissions.map((item) => item.categoryName).toSet().toList()..sort();

  List<Submission> get _visibleSubmissions {
    return _submissions
        .where(
          (item) => _showPending
              ? item.status == SubmissionStatus.submitted
              : _isDecided(item),
        )
        .where(
          (item) => _categoryFilter == null || item.categoryName == _categoryFilter,
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadEditions();
  }

  Future<void> _loadEditions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _festivalService.getEditions(
        includeDrafts: _session.can(AppPermissions.editionManage),
      );
      final reviewable = items
          .where((edition) => _reviewableStatuses.contains(edition.status))
          .toList();
      final selected = reviewable.isEmpty
          ? null
          : reviewable.firstWhere(
              (edition) => edition.status == EditionStatus.screening,
              orElse: () => reviewable.first,
            );
      final submissions = selected == null
          ? <Submission>[]
          : await _service.getEditionSubmissions(selected.id);
      if (!mounted) return;
      setState(() {
        _editions = reviewable;
        _edition = selected;
        _submissions = submissions;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Kuyruk yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _reloadSubmissions() async {
    final edition = _edition;
    if (edition == null) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _service.getEditionSubmissions(edition.id);
      if (!mounted) return;
      setState(() {
        _submissions = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Başvurular yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _changeEdition(Edition? edition) {
    setState(() {
      _edition = edition;
      _categoryFilter = null;
    });
    _reloadSubmissions();
  }

  Future<void> _openReview(Submission submission) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ScreeningReviewScreen(submissionId: submission.id),
      ),
    );
    if (mounted) _reloadSubmissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ön Eleme Kuyruğu'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading ? null : _loadEditions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _editions.isEmpty) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadEditions);
    }
    if (_editions.isEmpty) {
      return const EmptyView(
        icon: Icons.fact_check_outlined,
        message: 'Ön eleme aşamasında dönem yok. Direktör dönemi '
            '"Ön elemede" durumuna geçirdiğinde başvurular burada listelenir.',
      );
    }
    final edition = _edition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: DropdownButtonFormField<Edition>(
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
            onChanged: _isLoading ? null : _changeEdition,
          ),
        ),
        if (edition != null && edition.status != EditionStatus.screening)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Bu dönem ön eleme aşamasında değil; kararlar yalnızca görüntülenebilir.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text('Bekleyen ($_pendingCount)'),
              ),
              ButtonSegment(
                value: false,
                label: Text('Karar verilen ($_decidedCount)'),
              ),
            ],
            selected: {_showPending},
            onSelectionChanged: (selection) =>
                setState(() => _showPending = selection.first),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('Tüm kategoriler'),
                  selected: _categoryFilter == null,
                  onSelected: (_) => setState(() => _categoryFilter = null),
                ),
              ),
              for (final name in _categoryNames)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(name),
                    selected: _categoryFilter == name,
                    onSelected: (_) => setState(() => _categoryFilter = name),
                  ),
                ),
            ],
          ),
        ),
        if (_isLoading) const LinearProgressIndicator(),
        Expanded(child: _buildList()),
      ],
    );
  }

  Widget _buildList() {
    final submissions = _visibleSubmissions;
    if (submissions.isEmpty) {
      return EmptyView(
        icon: Icons.inbox_outlined,
        message: _showPending
            ? 'Bekleyen başvuru yok.'
            : 'Henüz karar verilmiş başvuru yok.',
      );
    }
    return RefreshIndicator(
      onRefresh: _reloadSubmissions,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        itemCount: submissions.length,
        itemBuilder: (context, index) {
          final submission = submissions[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.movie_outlined),
              title: Text(submission.filmTitle),
              subtitle: Text(
                '${submission.categoryName} · '
                'Gönderildi: ${formatDate(submission.submittedAt)}',
              ),
              trailing: StatusChip.submission(submission.status),
              onTap: () => _openReview(submission),
            ),
          );
        },
      ),
    );
  }
}