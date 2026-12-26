import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../models/film_models.dart';
import '../../services/film_service.dart';
import '../../services/session_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/film_dialogs.dart';

/// S12 — Film formu ve ekip yönetimi (FR-FILM-01, FR-FILM-02, FR-FILM-03).
class FilmFormScreen extends StatefulWidget {
  const FilmFormScreen({super.key, this.film});

  final Film? film;

  @override
  State<FilmFormScreen> createState() => _FilmFormScreenState();
}

class _FilmFormScreenState extends State<FilmFormScreen> {
  late final FilmService _service = FilmService();
  final SessionService _session = SessionService.instance;
  final _formKey = GlobalKey<FormState>();

  late final _titleController =
      TextEditingController(text: widget.film?.title ?? '');
  late final _synopsisController =
      TextEditingController(text: widget.film?.synopsis ?? '');
  late final _durationController = TextEditingController(
    text: widget.film?.durationMinutes.toString() ?? '',
  );
  late final _yearController = TextEditingController(
    text: widget.film?.productionYear.toString() ?? '${DateTime.now().year}',
  );
  late final _languageController =
      TextEditingController(text: widget.film?.language ?? 'Türkçe');
  late final _posterController =
      TextEditingController(text: widget.film?.posterUrl ?? '');
  late final _videoController =
      TextEditingController(text: widget.film?.videoUrl ?? '');

  late String _genre = Film.genres.contains(widget.film?.genre)
      ? widget.film!.genre
      : Film.genres.first;
  late Film? _film = widget.film;

  List<CrewMember> _crew = [];
  bool _isSaving = false;
  bool _isLoadingCrew = false;

  @override
  void initState() {
    super.initState();
    if (_film != null) _loadCrew();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _durationController.dispose();
    _yearController.dispose();
    _languageController.dispose();
    _posterController.dispose();
    _videoController.dispose();
    super.dispose();
  }

  Future<void> _loadCrew() async {
    final film = _film;
    if (film == null) return;
    setState(() {
      _isLoadingCrew = true;
    });
    try {
      final items = await _service.getCrew(film.id);
      if (!mounted) return;
      setState(() {
        _crew = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Ekip yüklenemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCrew = false;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = _session.user;
    if (user == null) return;
    final poster = _posterController.text.trim();
    final film = Film(
      id: _film?.id ?? '',
      ownerId: _film?.ownerId ?? user.id,
      ownerName: _film?.ownerName ?? user.fullName,
      title: _titleController.text.trim(),
      synopsis: _synopsisController.text.trim(),
      durationMinutes: int.parse(_durationController.text.trim()),
      productionYear: int.parse(_yearController.text.trim()),
      language: _languageController.text.trim(),
      genre: _genre,
      videoUrl: _videoController.text.trim(),
      isPublic: _film?.isPublic ?? false,
      posterUrl: poster.isEmpty ? null : poster,
    );
    final isNew = _film == null;
    setState(() {
      _isSaving = true;
    });
    try {
      final saved = await _service.saveFilm(film);
      if (!mounted) return;
      setState(() {
        _film = saved;
      });
      _showMessage(
        isNew
            ? 'Film eklendi. Şimdi ekip üyelerini ekleyebilirsin.'
            : 'Film güncellendi.',
      );
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Film kaydedilemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _editCrewMember({CrewMember? member}) async {
    final film = _film;
    if (film == null) return;
    final result = await showCrewMemberDialog(
      context,
      filmId: film.id,
      ownerId: film.ownerId,
      order: _crew.length,
      member: member,
    );
    if (result == null || !mounted) return;
    try {
      await _service.saveCrewMember(result);
      await _loadCrew();
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Ekip üyesi kaydedilemedi: $error');
    }
  }

  Future<void> _deleteCrewMember(CrewMember member) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Ekip üyesi silinsin mi?',
      message: '${member.fullName} (${member.job}) ekipten çıkarılacak.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    try {
      await _service.deleteCrewMember(member);
      await _loadCrew();
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Ekip üyesi silinemedi: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentYear = DateTime.now().year;
    return Scaffold(
      appBar: AppBar(title: Text(_film == null ? 'Yeni film' : 'Filmi düzenle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Film adı'),
                    validator: (value) =>
                        Validators.requiredText(value, field: 'Film adı'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _synopsisController,
                    maxLines: 4,
                    maxLength: 600,
                    decoration: const InputDecoration(
                      labelText: 'Özet',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) =>
                        Validators.requiredText(value, field: 'Özet'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Süre (dk)'),
                          validator: (value) => Validators.intInRange(
                            value,
                            min: 1,
                            max: 60,
                            field: 'Süre',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _yearController,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Yapım yılı'),
                          validator: (value) => Validators.intInRange(
                            value,
                            min: 1990,
                            max: currentYear + 1,
                            field: 'Yıl',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _languageController,
                          decoration: const InputDecoration(labelText: 'Dil'),
                          validator: (value) =>
                              Validators.requiredText(value, field: 'Dil'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _genre,
                          decoration: const InputDecoration(labelText: 'Tür'),
                          items: Film.genres
                              .map(
                                (genre) => DropdownMenuItem(
                                  value: genre,
                                  child: Text(genre),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) setState(() => _genre = value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _videoController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Video bağlantısı',
                      helperText: 'Gizli Vimeo veya YouTube bağlantısı',
                    ),
                    validator: (value) => Validators.url(value, isRequired: true),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _posterController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Poster bağlantısı (isteğe bağlı)',
                    ),
                    validator: Validators.url,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Filmi kaydet'),
                  ),
                  if (_film != null) ...[
                    const Divider(height: 48),
                    _buildCrewSection(theme),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrewSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Ekip', style: theme.textTheme.titleMedium)),
            TextButton.icon(
              onPressed: () => _editCrewMember(),
              icon: const Icon(Icons.person_add_alt_outlined),
              label: const Text('Ekip üyesi ekle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_isLoadingCrew)
          const Center(child: CircularProgressIndicator())
        else if (_crew.isEmpty)
          const Text('Henüz ekip üyesi yok. Örn. yönetmen, senarist.')
        else
          ..._crew.map(
            (member) => Card(
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(member.fullName),
                subtitle: Text(member.job),
                trailing: PopupMenuButton<String>(
                  tooltip: 'İşlemler',
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editCrewMember(member: member);
                    } else {
                      _deleteCrewMember(member);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                    PopupMenuItem(value: 'delete', child: Text('Sil')),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}