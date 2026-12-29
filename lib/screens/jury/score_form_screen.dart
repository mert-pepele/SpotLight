import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/statuses.dart';
import '../../models/festival_models.dart';
import '../../models/film_models.dart';
import '../../models/jury_models.dart';
import '../../models/submission_models.dart';
import '../../services/film_service.dart';
import '../../services/score_service.dart';
import '../../services/session_service.dart';
import '../../widgets/poster_image.dart';
import '../../widgets/score_slider.dart';
import '../../widgets/state_views.dart';

/// S20 — Puanlama formu (FR-JURY-03, FR-JURY-04).
class ScoreFormScreen extends StatefulWidget {
  const ScoreFormScreen({
    super.key,
    required this.submission,
    required this.edition,
    this.existing,
  });

  final Submission submission;
  final Edition edition;
  final Score? existing;

  @override
  State<ScoreFormScreen> createState() => _ScoreFormScreenState();
}

class _ScoreFormScreenState extends State<ScoreFormScreen> {
  late final ScoreService _service = ScoreService();
  late final FilmService _filmService = FilmService();
  final SessionService _session = SessionService.instance;
  late final _commentController =
      TextEditingController(text: widget.existing?.comment ?? '');

  static const _criteria = {
    'story': 'Hikâye',
    'direction': 'Yönetmenlik',
    'cinematography': 'Görüntü',
    'sound': 'Ses',
    'impact': 'Genel etki',
  };

  late final Map<String, int> _points = {
    'story': widget.existing?.story ?? 5,
    'direction': widget.existing?.direction ?? 5,
    'cinematography': widget.existing?.cinematography ?? 5,
    'sound': widget.existing?.sound ?? 5,
    'impact': widget.existing?.impact ?? 5,
  };

  Film? _film;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _canEdit => widget.edition.status == EditionStatus.judging;

  double get _average =>
      _points.values.reduce((a, b) => a + b) / _points.length;

  @override
  void initState() {
    super.initState();
    _loadFilm();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadFilm() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final film = await _filmService.getFilm(widget.submission.filmId);
      if (!mounted) return;
      setState(() {
        _film = film;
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

  Future<void> _save() async {
    final uid = _session.user?.id;
    if (uid == null) return;
    final comment = _commentController.text.trim();
    final score = Score(
      id: Score.buildId(widget.submission.id, uid),
      submissionId: widget.submission.id,
      editionId: widget.submission.editionId,
      categoryId: widget.submission.categoryId,
      juryId: uid,
      story: _points['story']!,
      direction: _points['direction']!,
      cinematography: _points['cinematography']!,
      sound: _points['sound']!,
      impact: _points['impact']!,
      comment: comment.isEmpty ? null : comment,
    );
    setState(() {
      _isSaving = true;
    });
    try {
      await _service.saveScore(
        score,
        widget.edition,
        isUpdate: widget.existing != null,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existing == null ? 'Puan kaydedildi.' : 'Puan güncellendi.',
          ),
        ),
      );
      Navigator.of(context).pop();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Puan kaydedilemedi: $error')),
      );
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
      appBar: AppBar(title: const Text('Puanlama')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    final film = _film;
    if (_errorMessage != null || film == null) {
      return ErrorView(
        message: _errorMessage ?? 'Film bulunamadı.',
        onRetry: _loadFilm,
      );
    }
    final theme = Theme.of(context);
    final canInteract = _canEdit && !_isSaving;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              height: 120,
              child: PosterImage(url: film.posterUrl),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(film.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('${film.genre} · ${film.durationMinutes} dk'),
                  Text('Kategori: ${widget.submission.categoryName}'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(film.synopsis),
        const SizedBox(height: 8),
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
        const Divider(height: 32),
        Text('Kriterler', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final entry in _criteria.entries)
          ScoreSlider(
            label: entry.value,
            value: _points[entry.key]!,
            onChanged: canInteract
                ? (value) => setState(() => _points[entry.key] = value)
                : null,
          ),
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            leading: const Icon(Icons.star),
            title: const Text('Ortalama'),
            trailing: Text(
              _average.toStringAsFixed(1),
              style: theme.textTheme.headlineSmall,
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _commentController,
          enabled: canInteract,
          maxLines: 3,
          maxLength: 500,
          decoration: const InputDecoration(
            labelText: 'Yorum (isteğe bağlı)',
            alignLabelWithHint: true,
          ),
        ),
        if (_canEdit)
          FilledButton.icon(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(
              widget.existing == null ? 'Puanı kaydet' : 'Puanı güncelle',
            ),
          )
        else
          Text(
            'Dönem jüri değerlendirmesi aşamasında olmadığı için puan '
            'kaydedilemez veya değiştirilemez.',
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }
}