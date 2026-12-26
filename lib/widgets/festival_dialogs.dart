import 'package:flutter/material.dart';

import '../core/utils/validators.dart';
import '../models/festival_models.dart';

// ---------- Festival düzenleme ----------

Future<Festival?> showFestivalEditorDialog(
  BuildContext context, {
  Festival? festival,
  required String createdBy,
}) {
  return showDialog<Festival>(
    context: context,
    builder: (_) =>
        _FestivalEditorDialog(festival: festival, createdBy: createdBy),
  );
}

class _FestivalEditorDialog extends StatefulWidget {
  const _FestivalEditorDialog({this.festival, required this.createdBy});

  final Festival? festival;
  final String createdBy;

  @override
  State<_FestivalEditorDialog> createState() => _FestivalEditorDialogState();
}

class _FestivalEditorDialogState extends State<_FestivalEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.festival?.name ?? '');
  late final _cityController =
      TextEditingController(text: widget.festival?.city ?? '');
  late final _descriptionController =
      TextEditingController(text: widget.festival?.description ?? '');
  late final _logoController =
      TextEditingController(text: widget.festival?.logoUrl ?? '');

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _descriptionController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final logo = _logoController.text.trim();
    Navigator.pop(
      context,
      Festival(
        id: widget.festival?.id ?? '',
        name: _nameController.text.trim(),
        city: _cityController.text.trim(),
        description: _descriptionController.text.trim(),
        createdBy: widget.festival?.createdBy ?? widget.createdBy,
        logoUrl: logo.isEmpty ? null : logo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.festival == null;
    return AlertDialog(
      title: Text(isNew ? 'Yeni festival' : 'Festivali düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Festival adı'),
                validator: (value) =>
                    Validators.requiredText(value, field: 'Festival adı'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'Şehir'),
                validator: (value) =>
                    Validators.requiredText(value, field: 'Şehir'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Açıklama'),
                validator: (value) =>
                    Validators.requiredText(value, field: 'Açıklama'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _logoController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Logo bağlantısı (isteğe bağlı)',
                ),
                validator: Validators.url,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Kaydet')),
      ],
    );
  }
}

// ---------- Kategori düzenleme ----------

Future<FilmCategory?> showCategoryEditorDialog(
  BuildContext context, {
  required String editionId,
  FilmCategory? category,
}) {
  return showDialog<FilmCategory>(
    context: context,
    builder: (_) =>
        _CategoryEditorDialog(editionId: editionId, category: category),
  );
}

class _CategoryEditorDialog extends StatefulWidget {
  const _CategoryEditorDialog({required this.editionId, this.category});

  final String editionId;
  final FilmCategory? category;

  @override
  State<_CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<_CategoryEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.category?.name ?? '');
  late final _durationController = TextEditingController(
    text: widget.category?.maxDurationMinutes.toString() ?? '30',
  );
  late final _descriptionController =
      TextEditingController(text: widget.category?.description ?? '');

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final description = _descriptionController.text.trim();
    Navigator.pop(
      context,
      FilmCategory(
        id: widget.category?.id ?? '',
        editionId: widget.editionId,
        name: _nameController.text.trim(),
        maxDurationMinutes: int.parse(_durationController.text.trim()),
        description: description.isEmpty ? null : description,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.category == null;
    return AlertDialog(
      title: Text(isNew ? 'Yeni kategori' : 'Kategoriyi düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Kategori adı',
                  hintText: 'Örn. Kurmaca',
                ),
                validator: (value) =>
                    Validators.requiredText(value, field: 'Kategori adı'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'En uzun süre (dakika)',
                ),
                validator: (value) => Validators.intInRange(
                  value,
                  min: 1,
                  max: 60,
                  field: 'Süre',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Açıklama (isteğe bağlı)',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Kaydet')),
      ],
    );
  }
}