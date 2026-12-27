import 'package:flutter/material.dart';

import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/submission_models.dart';
import '../../services/session_service.dart';
import '../../services/submission_service.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import 'submission_detail_screen.dart';

/// S14 — Başvurularım (FR-SUB-05, BR-06).
class SubmissionListScreen extends StatefulWidget {
  const SubmissionListScreen({super.key});

  @override
  State<SubmissionListScreen> createState() => _SubmissionListScreenState();
}

class _SubmissionListScreenState extends State<SubmissionListScreen> {
  late final SubmissionService _service = SubmissionService();
  final SessionService _session = SessionService.instance;
  final List<Submission> _submissions = [];
  SubmissionStatus? _filter;
  bool _isLoading = true;
  String? _errorMessage;

  List<Submission> get _visibleSubmissions => _filter == null
      ? _submissions
      : _submissions.where((item) => item.status == _filter).toList();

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
      final items = await _service.getMySubmissions(uid);
      if (!mounted) return;
      setState(() {
        _submissions
          ..clear()
          ..addAll(items);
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

  Future<void> _openDetail(Submission submission) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubmissionDetailScreen(submissionId: submission.id),
      ),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Başvurularım'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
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
          for (final status in SubmissionStatus.values)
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
    final submissions = _visibleSubmissions;
    if (submissions.isEmpty) {
      return EmptyView(
        icon: Icons.assignment_outlined,
        message: _submissions.isEmpty
            ? 'Henüz başvurun yok. Filmlerim ekranından bir film seçip '
                'festivale başvurabilirsin.'
            : 'Bu filtrede başvuru yok.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
        itemCount: submissions.length,
        itemBuilder: (context, index) {
          final submission = submissions[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: Text(submission.filmTitle),
              subtitle: Text(
                '${submission.editionTitle} · ${submission.categoryName}\n'
                'Oluşturuldu: ${formatDate(submission.createdAt)}',
              ),
              isThreeLine: true,
              trailing: StatusChip.submission(submission.status),
              onTap: () => _openDetail(submission),
            ),
          );
        },
      ),
    );
  }
}