import 'package:flutter/material.dart';

import '../../core/constants/statuses.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/festival_models.dart';
import '../../services/festival_service.dart';
import '../../services/session_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/festival_dialogs.dart';
import '../../widgets/state_views.dart';

/// S10 — Dönem formu ve kategori yönetimi (FR-FEST-02, FR-FEST-03, FR-FEST-05).
class EditionFormScreen extends StatefulWidget {
  const EditionFormScreen({super.key, this.edition});

  final Edition? edition;

  @override
  State<EditionFormScreen> createState() => _EditionFormScreenState();
}

class _EditionFormScreenState extends State<EditionFormScreen> {
  late final FestivalService _service = FestivalService();
  final SessionService _session = SessionService.instance;
  final _formKey = GlobalKey<FormState>();
  late final _yearController = TextEditingController(
    text: widget.edition?.year.toString() ?? '${DateTime.now().year + 1}',
  );
  late final _titleController =
      TextEditingController(text: widget.edition?.title ?? '');

  late Edition? _edition = widget.edition;
  late String? _festivalId = widget.edition?.festivalId;
  late DateTime? _submissionStart = widget.edition?.submissionStart;
  late DateTime? _submissionEnd = widget.edition?.submissionEnd;
  late DateTime? _festivalStart = widget.edition?.festivalStart;
  late DateTime? _festivalEnd = widget.edition?.festivalEnd;

  List<Festival> _festivals = [];
  List<FilmCategory> _categories = [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isLoadingCategories = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFestivals();
    if (_edition != null) _loadCategories();
  }

  @override
  void dispose() {
    _yearController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadFestivals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final items = await _service.getFestivals();
      if (!mounted) return;
      setState(() {
        _festivals = items;
        if (!items.any((festival) => festival.id == _festivalId)) {
          _festivalId = null;
        }
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Festivaller yüklenemedi: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadCategories() async {
    final edition = _edition;
    if (edition == null) return;
    setState(() {
      _isLoadingCategories = true;
    });
    try {
      final items = await _service.getCategories(edition.id);
      if (!mounted) return;
      setState(() {
        _categories = items;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Kategoriler yüklenemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  DateTime _endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59);

  String? _validateDates() {
    if (_submissionStart == null ||
        _submissionEnd == null ||
        _festivalStart == null ||
        _festivalEnd == null) {
      return 'Tüm tarihleri seçin.';
    }
    return FestivalService.validateDates(
      submissionStart: _submissionStart!,
      submissionEnd: _endOfDay(_submissionEnd!),
      festivalStart: _festivalStart!,
      festivalEnd: _endOfDay(_festivalEnd!),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dateError = _validateDates();
    if (dateError != null) {
      _showMessage(dateError);
      return;
    }
    final festival =
        _festivals.firstWhere((festival) => festival.id == _festivalId);
    final edition = Edition(
      id: _edition?.id ?? '',
      festivalId: festival.id,
      festivalName: festival.name,
      year: int.parse(_yearController.text.trim()),
      title: _titleController.text.trim(),
      status: _edition?.status ?? EditionStatus.draft,
      submissionStart: _submissionStart!,
      submissionEnd: _endOfDay(_submissionEnd!),
      festivalStart: _festivalStart!,
      festivalEnd: _endOfDay(_festivalEnd!),
      createdBy: _edition?.createdBy ?? _session.user?.id ?? '',
    );
    final isNew = _edition == null;
    setState(() {
      _isSaving = true;
    });
    try {
      final saved = await _service.saveEdition(edition);
      if (!mounted) return;
      setState(() {
        _edition = saved;
      });
      _showMessage(
        isNew
            ? 'Dönem oluşturuldu. Şimdi kategorileri ekleyebilirsin.'
            : 'Dönem güncellendi.',
      );
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Dönem kaydedilemedi: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _editCategory({FilmCategory? category}) async {
    final edition = _edition;
    if (edition == null) return;
    final result = await showCategoryEditorDialog(
      context,
      editionId: edition.id,
      category: category,
    );
    if (result == null || !mounted) return;
    try {
      await _service.saveCategory(result);
      if (!mounted) return;
      _showMessage(category == null ? 'Kategori eklendi.' : 'Kategori güncellendi.');
      await _loadCategories();
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage('Kategori kaydedilemedi: $error');
    }
  }

  Future<void> _deleteCategory(FilmCategory category) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Kategori silinsin mi?',
      message: '"${category.name}" kategorisi silinecek.',
      confirmLabel: 'Sil',
    );
    if (!confirmed || !mounted) return;
    try {
      await _service.deleteCategory(category);
      if (!mounted) return;
      _showMessage('Kategori silindi.');
      await _loadCategories();
    } on Exception catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    }
  }

  Future<void> _pickDate(
    DateTime? current,
    ValueChanged<DateTime> onPicked,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => onPicked(picked));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_edition == null ? 'Yeni dönem' : 'Dönemi düzenle'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const LoadingView();
    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadFestivals);
    }
    if (_festivals.isEmpty) {
      return const EmptyView(
        icon: Icons.business_outlined,
        message: 'Dönem oluşturmak için önce bir festival tanımlanmalı. '
            'Festivalleri Admin, Festival Dönemleri ekranından yönetir.',
      );
    }
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _festivalId,
                  decoration: const InputDecoration(labelText: 'Festival'),
                  items: _festivals
                      .map(
                        (festival) => DropdownMenuItem(
                          value: festival.id,
                          child: Text(festival.name),
                        ),
                      )
                      .toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _festivalId = value),
                  validator: (value) => value == null ? 'Festival seçin.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Yıl'),
                  validator: (value) => Validators.intInRange(
                    value,
                    min: 2020,
                    max: 2100,
                    field: 'Yıl',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Dönem başlığı',
                    hintText: 'Örn. SpotLight 2027',
                  ),
                  validator: (value) =>
                      Validators.requiredText(value, field: 'Başlık'),
                ),
                const SizedBox(height: 24),
                Text('Tarihler', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                _dateField(
                  'Başvuru başlangıcı',
                  _submissionStart,
                  (date) => _submissionStart = date,
                ),
                _dateField(
                  'Başvuru bitişi',
                  _submissionEnd,
                  (date) => _submissionEnd = date,
                ),
                _dateField(
                  'Festival başlangıcı',
                  _festivalStart,
                  (date) => _festivalStart = date,
                ),
                _dateField(
                  'Festival bitişi',
                  _festivalEnd,
                  (date) => _festivalEnd = date,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Dönemi kaydet'),
                ),
                if (_edition != null) ...[
                  const Divider(height: 48),
                  _buildCategorySection(theme),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateField(
    String label,
    DateTime? value,
    ValueChanged<DateTime> onPicked,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OutlinedButton.icon(
        onPressed: _isSaving ? null : () => _pickDate(value, onPicked),
        icon: const Icon(Icons.calendar_today_outlined),
        label: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '$label: ${value == null ? 'Seçilmedi' : formatDate(value)}',
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Kategoriler', style: theme.textTheme.titleMedium),
            ),
            TextButton.icon(
              onPressed: () => _editCategory(),
              icon: const Icon(Icons.add),
              label: const Text('Kategori ekle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_isLoadingCategories)
          const Center(child: CircularProgressIndicator())
        else if (_categories.isEmpty)
          const Text('Henüz kategori yok. Örn. Kurmaca, Belgesel, Animasyon.')
        else
          ..._categories.map(
            (category) => Card(
              child: ListTile(
                title: Text(category.name),
                subtitle: Text('En fazla ${category.maxDurationMinutes} dk'),
                trailing: PopupMenuButton<String>(
                  tooltip: 'İşlemler',
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editCategory(category: category);
                    } else {
                      _deleteCategory(category);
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