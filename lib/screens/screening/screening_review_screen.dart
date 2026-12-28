import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/permissions.dart';
import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../models/festival_models.dart';
import '../../models/film_models.dart';
import '../../models/submission_models.dart';
import '../../services/festival_service.dart';
import '../../services/film_service.dart';
import '../../services/screening_service.dart';
import '../../services/session_service.dart';
import '../../services/submission_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

/// S17 — Ön eleme değerlendirme (FR-SCR-02, BR-07).
class ScreeningReviewScreen extends StatefulWidget {
  const ScreeningReviewScreen({super.key, required this.submissionId});

  final String submissionId;

  @override
  State<ScreeningReviewScreen> createState() => _ScreeningReviewScreenState();
}

class _ScreeningReviewScreenState extends State<ScreeningReviewScreen> {
  late final SubmissionService _submissionService = SubmissionService();
  late final ScreeningService _service = ScreeningService();
  late final FestivalService _festivalService = FestivalService();
  late final FilmService _filmService = FilmService();
  final SessionService _session = SessionService.instance;
  final _noteController = TextEditingController();

  Submission? _submission;
  Edition? _edition;
  Film? _film;
  List<CrewMember> _crew = [];
  ScreeningReview? _review;
  SubmissionStatus _decision = SubmissionStatus.shortlisted;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  String? _decisionError;

  bool get _hasPermission => _session.can(AppPermissions.screeningDecide);

  bool get _canDecide {
    final submission = _submission;
    final edition = _edition;
    return submission != null &&
        edition != null &&
        _hasPermission &&
        submission.status == SubmissionStatus.submitted &&
        edition.status == EditionStatus.screening;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final submission =
          await _submissionService.getSubmission(widget.submissionId);
      final edition = await _festivalService.getEdition(submission.editionId);
      final film = await _filmService.getFilm(submission.filmId);
      final crew = await _filmService.getCrew(submission.filmId);
      final review = await _submissionService.getScreeningReview(submission.id);
      if (!mounted) return;
      setState(() {
        _submission = submission;
        _edition = edition;
        _film = film;
        _crew = crew;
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

  Future<void> _save() async {
    final submission = _submission;
    final edition = _edition;
    if (submission == null || edition == null) return;
    final note = _noteController.text;
    final error = ScreeningService.validateDecision(
      submission: submission,
      edition: edition,
      decision: _decision,
      note: note,
    );
    if (error != null) {
      setState(() => _decisionError = error);
      return;
    }
    final accepted = _decision == SubmissionStatus.shortlisted;
    final confirmed = await showConfirmDialog(
      context,
      title: accepted ? 'Seçkiye alınsın mı?' : 'Reddedilsin mi?',
      message: '"${submission.filmTitle}" için karar kaydedilecek ve yapımcıya '
          'bildirim gönderilecek. Karar sonradan değiştirilemez.',
      confirmLabel: accepted ? 'Seçkiye al' : 'Reddet',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _isSaving = true;
      _decisionError = null;
    });
    try {
      await _service.decide(
        submission: submission,
        edition: edition,
        decision: _decision,
        note: note,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(accepted ? 'Film seçkiye alındı.' : 'Başvuru reddedildi.'),
        ),
      );
      Navigator.of(context).pop();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _decisionError = error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Bağlantı kopyalandı.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ön Eleme Değerlendirme')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    final submission = _submission;
    final film = _film;
    if (_errorMessage != null || submission == null || film == null) {
      return ErrorView(
        message: _errorMessage ?? 'Başvuru bulunamadı.',
        onRetry: _load,
      );
    }
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              height: 150,
              child: PosterImage(url: film.posterUrl),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(film.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    '${film.genre} · ${film.durationMinutes} dk · '
                    '${film.productionYear}',
                  ),
                  Text('Yapımcı: ${film.ownerName}'),
                  Text('Kategori: ${submission.categoryName}'),
                  const SizedBox(height: 8),
                  StatusChip.submission(submission.status),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Özet', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(film.synopsis),
        const SizedBox(height: 16),
        Text('Film bağlantısı', style: theme.textTheme.titleMedium),
        Row(
          children: [
            Expanded(child: SelectableText(film.videoUrl)),
            IconButton(
              tooltip: 'Bağlantıyı kopyala',
              onPressed: () => _copyLink(film.videoUrl),
              icon: const Icon(Icons.copy_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Ekip', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          _crew.isEmpty
              ? 'Ekip bilgisi yok.'
              : _crew.map((member) => '${member.fullName} (${member.job})').join(', '),
        ),
        const Divider(height: 40),
        if (_canDecide)
          _buildDecisionPanel(theme)
        else if (_review != null)
          Card(
            child: ListTile(
              leading: Icon(
                _review!.decision == SubmissionStatus.shortlisted
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
              ),
              title: Text('Karar: ${_review!.decision.label}'),
              subtitle: Text(
                '${_review!.screenerName} · ${formatDateTime(_review!.createdAt)}'
                '${_review!.note == null ? '' : '\nNot: ${_review!.note}'}',
              ),
            ),
          )
        else
          Text(
            !_hasPermission
                ? 'Karar verme yetkin yok; başvuruyu yalnızca görüntüleyebilirsin.'
                : 'Dönem ön eleme aşamasında olmadığı için karar verilemez.',
            style: theme.textTheme.bodyMedium,
          ),
      ],
    );
  }

  Widget _buildDecisionPanel(ThemeData theme) {
    final isReject = _decision == SubmissionStatus.rejected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Karar', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<SubmissionStatus>(
          segments: const [
            ButtonSegment(
              value: SubmissionStatus.shortlisted,
              label: Text('Seçkiye al'),
              icon: Icon(Icons.check),
            ),
            ButtonSegment(
              value: SubmissionStatus.rejected,
              label: Text('Reddet'),
              icon: Icon(Icons.close),
            ),
          ],
          selected: {_decision},
          onSelectionChanged: _isSaving
              ? null
              : (selection) => setState(() {
                    _decision = selection.first;
                    _decisionError = null;
                  }),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          maxLines: 3,
          maxLength: 300,
          decoration: InputDecoration(
            labelText: isReject ? 'Not (zorunlu)' : 'Not (isteğe bağlı)',
            alignLabelWithHint: true,
          ),
        ),
        if (_decisionError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _decisionError!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        FilledButton.icon(
          onPressed: _isSaving ? null : _save,
          icon: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.gavel_outlined),
          label: const Text('Kararı kaydet'),
        ),
      ],
    );
  }
}