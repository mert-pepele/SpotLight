import 'package:flutter/material.dart';

import '../../core/constants/statuses.dart';
import '../../models/festival_models.dart';
import '../../models/jury_models.dart';
import '../../models/submission_models.dart';
import '../../services/festival_service.dart';
import '../../services/score_service.dart';
import '../../services/session_service.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import 'score_form_screen.dart';

/// S19 — Jüri değerlendirme listesi (FR-JURY-02).
class JuryEvaluationScreen extends StatefulWidget {
  const JuryEvaluationScreen({super.key});

  @override
  State<JuryEvaluationScreen> createState() => _JuryEvaluationScreenState();
}

class _AssignmentGroup {
  const _AssignmentGroup({
    required this.assignment,
    required this.edition,
    required this.submissions,
  });

  final JuryAssignment assignment;
  final Edition edition;
  final List<Submission> submissions;
}

class _JuryEvaluationScreenState extends State<JuryEvaluationScreen> {
  late final ScoreService _service = ScoreService();
  late final FestivalService _festivalService = FestivalService();
  final SessionService _session = SessionService.instance;

  List<_AssignmentGroup> _groups = [];
  Map<String, Score> _scores = {};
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
      final assignments = await _service.getMyAssignments(uid);
      final scores = await _service.getMyScores(uid);
      final editions = <String, Edition>{};
      final groups = <_AssignmentGroup>[];
      for (final assignment in assignments) {
        var edition = editions[assignment.editionId];
        if (edition == null) {
          try {
            edition = await _festivalService.getEdition(assignment.editionId);
          } on Exception {
            // Taslak dönemler jüriye görünmez; bu atama atlanır.
            continue;
          }
          editions[assignment.editionId] = edition;
        }
        final submissions = await _service.getShortlisted(
          editionId: assignment.editionId,
          categoryId: assignment.categoryId,
        );
        groups.add(
          _AssignmentGroup(
            assignment: assignment,
            edition: edition,
            submissions: submissions,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _groups = groups;
        _scores = scores;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Atamalar yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openForm(Submission submission, Edition edition) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ScoreFormScreen(
          submission: submission,
          edition: edition,
          existing: _scores[submission.id],
        ),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jüri Değerlendirme'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading ? null : _load,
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
      return ErrorView(message: _errorMessage!, onRetry: _load);
    }
    if (_groups.isEmpty) {
      return const EmptyView(
        icon: Icons.star_outline,
        message: 'Henüz bir kategoriye jüri olarak atanmadın.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _groups.length,
        itemBuilder: (context, index) => _buildGroup(_groups[index]),
      ),
    );
  }

  Widget _buildGroup(_AssignmentGroup group) {
    final theme = Theme.of(context);
    final total = group.submissions.length;
    final scored =
        group.submissions.where((item) => _scores.containsKey(item.id)).length;
    final isJudging = group.edition.status == EditionStatus.judging;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${group.edition.title} – ${group.assignment.categoryName}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                StatusChip.edition(group.edition.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('$scored / $total film puanlandı'),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: total == 0 ? 0 : scored / total),
            if (!isJudging)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Puanlama, dönem "Jüri değerlendirmesinde" olduğunda açılır.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 8),
            if (group.submissions.isEmpty)
              const Text('Bu kategoride seçki filmi yok.')
            else
              ...group.submissions.map((submission) {
                final score = _scores[submission.id];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    score == null ? Icons.radio_button_unchecked : Icons.check_circle,
                    color: score == null
                        ? theme.colorScheme.outline
                        : theme.colorScheme.primary,
                  ),
                  title: Text(submission.filmTitle),
                  subtitle: Text(
                    score == null
                        ? 'Henüz puanlanmadı'
                        : 'Puanın: ${score.average.toStringAsFixed(1)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openForm(submission, group.edition),
                );
              }),
          ],
        ),
      ),
    );
  }
}