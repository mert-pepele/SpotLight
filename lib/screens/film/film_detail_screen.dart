import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/permissions.dart';
import '../../models/film_models.dart';
import '../../models/submission_models.dart';
import '../../services/film_service.dart';
import '../../services/session_service.dart';
import '../../services/submission_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';
import '../submission/submission_create_sheet.dart';
import '../submission/submission_detail_screen.dart';
import 'film_form_screen.dart';
import '../discover/favorite_button.dart';

/// S13 — Film detayı (FR-FILM-02, FR-FILM-04, FR-SUB-01).
class FilmDetailScreen extends StatefulWidget {
  const FilmDetailScreen({super.key, required this.filmId});

  final String filmId;

  @override
  State<FilmDetailScreen> createState() => _FilmDetailScreenState();
}

class _FilmDetailScreenState extends State<FilmDetailScreen> {
  late final FilmService _service = FilmService();
  late final SubmissionService _submissionService = SubmissionService();
  final SessionService _session = SessionService.instance;
  Film? _film;
  List<CrewMember> _crew = [];
  List<Submission> _submissions = [];
  bool _isLoading = true;
  bool _isWorking = false;
  String? _errorMessage;

  bool get _isOwner =>
      _film != null && _film!.ownerId == _session.user?.id;

  bool get _canApply =>
      _isOwner && _session.can(AppPermissions.submissionOwn);

  /// Video bağlantısı yalnızca sahibine, ön eleme ve jüriye gösterilir.
  bool get _canSeeVideo =>
      _isOwner ||
      _session.can(AppPermissions.submissionReview) ||
      _session.can(AppPermissions.scoreSubmit);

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
      final film = await _service.getFilm(widget.filmId);
      final crew = await _service.getCrew(widget.filmId);
      final uid = _session.user?.id;
      final submissions = uid != null && film.ownerId == uid
          ? await _submissionService.getFilmSubmissions(
              filmId: film.id,
              ownerId: uid,
            )
          : <Submission>[];
      if (!mounted) return;
      setState(() {
        _film = film;
        _crew = crew;
        _submissions = submissions;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Film yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _edit() async {
    final film = _film;
    if (film == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => FilmFormScreen(film: film)),
    );
    if (mounted) _load();
  }

  Future<void> _delete() async {
    final film = _film;
    if (film == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Film silinsin mi?',
      message: '"${film.title}" ve ekip bilgileri silinecek.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _isWorking = true;
    });
    try {
      await _service.deleteFilm(film);
      if (!mounted) return;
      Navigator.of(context).pop();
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

  Future<void> _apply() async {
    final film = _film;
    if (film == null) return;
    final submissionId = await showSubmissionCreateSheet(context, film);
    if (submissionId == null || !mounted) return;
    _showMessage('Taslak başvuru oluşturuldu.');
    await _openSubmission(submissionId);
  }

  Future<void> _openSubmission(String submissionId) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubmissionDetailScreen(submissionId: submissionId),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _copyVideoLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    _showMessage('Bağlantı kopyalandı.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_film?.title ?? 'Film'),
        actions: [
          if (_film?.isPublic ?? false) FavoriteButton(film: _film!),
          if (_isOwner) ...[
            IconButton(
              tooltip: 'Düzenle',
              onPressed: _isWorking ? null : _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Sil',
              onPressed: _isWorking ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    final film = _film;
    if (_errorMessage != null || film == null) {
      return ErrorView(
        message: _errorMessage ?? 'Film bulunamadı.',
        onRetry: _load,
      );
    }
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_isWorking) const LinearProgressIndicator(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                height: 180,
                child: PosterImage(url: film.posterUrl),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(film.title, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('${film.genre} · ${film.productionYear}'),
                    Text('${film.durationMinutes} dk · ${film.language}'),
                    const SizedBox(height: 8),
                    Text(
                      'Yapımcı: ${film.ownerName}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (film.isPublic) ...[
                      const SizedBox(height: 8),
                      StatusChip(label: 'Seçkide', color: Colors.green.shade700),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (_canApply) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isWorking ? null : _apply,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Festivale başvur'),
            ),
          ],
          const SizedBox(height: 24),
          Text('Özet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(film.synopsis),
          if (_canSeeVideo) ...[
            const SizedBox(height: 24),
            Text('Film bağlantısı', style: theme.textTheme.titleMedium),
            Row(
              children: [
                Expanded(child: SelectableText(film.videoUrl)),
                IconButton(
                  tooltip: 'Bağlantıyı kopyala',
                  onPressed: () => _copyVideoLink(film.videoUrl),
                  icon: const Icon(Icons.copy_outlined),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text('Ekip', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_crew.isEmpty)
            const Text('Ekip bilgisi eklenmemiş.')
          else
            ..._crew.map(
              (member) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(member.fullName),
                subtitle: Text(member.job),
              ),
            ),
          if (_isOwner) ...[
            const SizedBox(height: 24),
            Text('Başvurular', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_submissions.isEmpty)
              const Text('Bu film henüz bir festivale başvurmadı.')
            else
              ..._submissions.map(
                (submission) => Card(
                  child: ListTile(
                    title: Text(submission.editionTitle),
                    subtitle: Text(submission.categoryName),
                    trailing: StatusChip.submission(submission.status),
                    onTap: () => _openSubmission(submission.id),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}