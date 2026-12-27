import 'package:flutter/material.dart';

import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../models/film_models.dart';
import '../../models/submission_models.dart';
import '../../services/festival_service.dart';
import '../../services/film_service.dart';
import '../../services/session_service.dart';
import '../../services/submission_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import '../film/film_detail_screen.dart';

/// S15 — Başvuru detayı (FR-SUB-02, 03, 04, 06).
class SubmissionDetailScreen extends StatefulWidget {
  const SubmissionDetailScreen({super.key, required this.submissionId});

  final String submissionId;

  @override
  State<SubmissionDetailScreen> createState() => _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends State<SubmissionDetailScreen> {
  late final SubmissionService _service = SubmissionService();
  late final FestivalService _festivalService = FestivalService();
  late final FilmService _filmService = FilmService();
  final SessionService _session = SessionService.instance;

  Submission? _submission;
  Edition? _edition;
  Film? _film;
  ScreeningReview? _review;
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  bool get _isOwner => _submission?.ownerId == _session.user?.id;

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
      final submission = await _service.getSubmission(widget.submissionId);
      final edition = await _festivalService.getEdition(submission.editionId);
      final film = await _filmService.getFilm(submission.filmId);
      final isDecided = submission.status == SubmissionStatus.shortlisted ||
          submission.status == SubmissionStatus.rejected;
      final review =
          isDecided ? await _service.getScreeningReview(submission.id) : null;
      if (!mounted) return;
      setState(() {
        _submission = submission;
        _edition = edition;
        _film = film;
        _review = review;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Başvuru yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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

  Future<void> _changeCategory() async {
    final submission = _submission;
    final film = _film;
    if (submission == null || film == null) return;
    final categories =
        await _festivalService.getCategories(submission.editionId);
    if (!mounted) return;
    final selected = await showDialog<FilmCategory>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Kategori seç'),
        children: categories
            .map(
              (category) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, category),
                child: Text(
                  '${category.name} (en fazla ${category.maxDurationMinutes} dk)',
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null || !mounted) return;
    await _runAction(
      () async {
        await _service.changeCategory(
          submission,
          selected,
          filmDurationMinutes: film.durationMinutes,
        );
        await _load();
      },
      successMessage: 'Kategori güncellendi.',
    );
  }

  Future<void> _submit() async {
    final submission = _submission;
    final edition = _edition;
    if (submission == null || edition == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Başvuru gönderilsin mi?',
      message: 'Gönderdikten sonra başvuruyu düzenleyemezsin. '
          'Ön eleme başlayana kadar geri çekebilirsin.',
      confirmLabel: 'Gönder',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _service.submit(submission, edition);
        await _load();
      },
      successMessage: 'Başvuru gönderildi.',
    );
  }

  Future<void> _withdraw() async {
    final submission = _submission;
    final edition = _edition;
    if (submission == null || edition == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Başvuru geri çekilsin mi?',
      message: 'Geri çekilen başvuru bu döneme tekrar gönderilemez.',
      confirmLabel: 'Geri çek',
    );
    if (!confirmed || !mounted) return;
    await _runAction(
      () async {
        await _service.withdraw(submission, edition);
        await _load();
      },
      successMessage: 'Başvuru geri çekildi.',
    );
  }

  Future<void> _deleteDraft() async {
    final submission = _submission;
    if (submission == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Taslak silinsin mi?',
      message: '"${submission.filmTitle}" için hazırlanan taslak silinecek.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    await _runAction(() async {
      await _service.deleteDraft(submission);
      if (!mounted) return;
      Navigator.of(context).pop();
    });
  }

  void _openFilm() {
    final submission = _submission;
    if (submission == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FilmDetailScreen(filmId: submission.filmId),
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
      appBar: AppBar(title: const Text('Başvuru detayı')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    final submission = _submission;
    final edition = _edition;
    if (_errorMessage != null || submission == null || edition == null) {
      return ErrorView(
        message: _errorMessage ?? 'Başvuru bulunamadı.',
        onRetry: _load,
      );
    }
    final theme = Theme.of(context);
    final status = submission.status;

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
                          submission.filmTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      StatusChip.submission(status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(submission.editionTitle),
                  Text('Kategori: ${submission.categoryName}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Süreç', style: theme.textTheme.titleMedium),
          _step(
            Icons.edit_note_outlined,
            'Taslak oluşturuldu',
            formatDateTime(submission.createdAt),
            done: true,
          ),
          _step(
            Icons.send_outlined,
            'Gönderildi',
            submission.submittedAt == null
                ? 'Henüz gönderilmedi'
                : formatDateTime(submission.submittedAt),
            done: submission.submittedAt != null,
          ),
          if (status == SubmissionStatus.withdrawn)
            _step(Icons.undo_outlined, 'Geri çekildi', '', done: true)
          else
            _step(
              Icons.fact_check_outlined,
              submission.decidedAt == null
                  ? 'Ön eleme bekleniyor'
                  : 'Ön eleme: ${status.label}',
              submission.decidedAt == null
                  ? ''
                  : formatDateTime(submission.decidedAt),
              done: submission.decidedAt != null,
            ),
          if (_review?.note != null) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.comment_outlined),
                title: const Text('Ön eleme notu'),
                subtitle: Text(_review!.note!),
              ),
            ),
          ],
          const SizedBox(height: 24),
          if (_isOwner && status == SubmissionStatus.draft) ...[
            FilledButton.icon(
              onPressed: _isWorking ? null : _submit,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Başvuruyu gönder'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _isWorking ? null : _changeCategory,
              icon: const Icon(Icons.category_outlined),
              label: const Text('Kategoriyi değiştir'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _isWorking ? null : _deleteDraft,
              icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              label: Text(
                'Taslağı sil',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
          if (_isOwner && SubmissionService.canWithdraw(submission, edition))
            OutlinedButton.icon(
              onPressed: _isWorking ? null : _withdraw,
              icon: const Icon(Icons.undo_outlined),
              label: const Text('Başvuruyu geri çek'),
            ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _openFilm,
            icon: const Icon(Icons.movie_outlined),
            label: const Text('Filmi görüntüle'),
          ),
        ],
      ),
    );
  }

  Widget _step(
    IconData icon,
    String title,
    String subtitle, {
    required bool done,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: done ? theme.colorScheme.primary : theme.colorScheme.outline,
      ),
      title: Text(title),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
    );
  }
}