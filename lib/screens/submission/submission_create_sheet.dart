import 'package:flutter/material.dart';

import '../../models/festival_models.dart';
import '../../models/film_models.dart';
import '../../services/festival_service.dart';
import '../../services/submission_service.dart';
import '../../widgets/state_views.dart';

/// S13'ten açılan başvuru oluşturma paneli (FR-SUB-01).
/// Oluşturulan başvurunun kimliğini döndürür.
Future<String?> showSubmissionCreateSheet(BuildContext context, Film film) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => SubmissionCreateSheet(film: film),
  );
}

class SubmissionCreateSheet extends StatefulWidget {
  const SubmissionCreateSheet({super.key, required this.film});

  final Film film;

  @override
  State<SubmissionCreateSheet> createState() => _SubmissionCreateSheetState();
}

class _SubmissionCreateSheetState extends State<SubmissionCreateSheet> {
  late final FestivalService _festivalService = FestivalService();
  late final SubmissionService _submissionService = SubmissionService();

  List<Edition> _editions = [];
  List<FilmCategory> _categories = [];
  Edition? _edition;
  FilmCategory? _category;
  bool _isLoading = true;
  bool _isLoadingCategories = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEditions();
  }

  Future<void> _loadEditions() async {
    try {
      final items = await _festivalService.getEditions(includeDrafts: false);
      if (!mounted) return;
      setState(() {
        _editions =
            items.where((edition) => edition.isAcceptingSubmissions).toList();
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Dönemler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _selectEdition(Edition? edition) async {
    setState(() {
      _edition = edition;
      _category = null;
      _categories = [];
      _isLoadingCategories = edition != null;
      _errorMessage = null;
    });
    if (edition == null) return;
    try {
      final items = await _festivalService.getCategories(edition.id);
      if (!mounted) return;
      setState(() {
        _categories = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Kategoriler yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  Future<void> _create() async {
    final edition = _edition;
    final category = _category;
    if (edition == null || category == null) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final id = await _submissionService.createDraft(
        film: widget.film,
        edition: edition,
        category: category,
      );
      if (!mounted) return;
      Navigator.pop(context, id);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = _category;
    final fitError = category == null
        ? null
        : SubmissionService.validateCategoryFit(
            widget.film.durationMinutes,
            category,
          );
    final canCreate =
        !_isSaving && _edition != null && category != null && fitError == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: _isLoading
          ? const SizedBox(height: 200, child: LoadingView())
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Başvuru: ${widget.film.title}',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  'Film süresi: ${widget.film.durationMinutes} dk',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                if (_editions.isEmpty)
                  const Text('Şu an başvuruya açık bir dönem yok.')
                else ...[
                  DropdownButtonFormField<Edition>(
                    initialValue: _edition,
                    decoration: const InputDecoration(labelText: 'Dönem'),
                    items: _editions
                        .map(
                          (edition) => DropdownMenuItem(
                            value: edition,
                            child: Text(edition.title),
                          ),
                        )
                        .toList(),
                    onChanged: _isSaving ? null : _selectEdition,
                  ),
                  const SizedBox(height: 16),
                  if (_isLoadingCategories)
                    const LinearProgressIndicator()
                  else if (_edition != null && _categories.isEmpty)
                    const Text('Bu dönemde henüz kategori yok.')
                  else if (_edition != null)
                    DropdownButtonFormField<FilmCategory>(
                      key: ValueKey(_edition!.id),
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: _categories
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(
                                '${item.name} (en fazla ${item.maxDurationMinutes} dk)',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _isSaving
                          ? null
                          : (value) => setState(() => _category = value),
                    ),
                  if (fitError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      fitError,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: canCreate ? _create : null,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Taslak oluştur'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Taslağı inceleyip daha sonra gönderebilirsin.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
    );
  }
}