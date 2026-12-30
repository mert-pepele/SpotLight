import 'package:flutter/material.dart';

import '../core/utils/validators.dart';
import '../models/festival_models.dart';
import '../models/jury_models.dart';

/// Ödül ekleme / düzenleme diyaloğu (FR-AWD-01).
Future<Award?> showAwardEditorDialog(
  BuildContext context, {
  required String editionId,
  required List<FilmCategory> categories,
  Award? award,
}) {
  return showDialog<Award>(
    context: context,
    builder: (_) => _AwardEditorDialog(
      editionId: editionId,
      categories: categories,
      award: award,
    ),
  );
}

class _AwardEditorDialog extends StatefulWidget {
  const _AwardEditorDialog({
    required this.editionId,
    required this.categories,
    this.award,
  });

  final String editionId;
  final List<FilmCategory> categories;
  final Award? award;

  @override
  State<_AwardEditorDialog> createState() => _AwardEditorDialogState();
}

class _AwardEditorDialogState extends State<_AwardEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.award?.name ?? '');
  late String? _categoryId = widget.award?.categoryId;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final award = widget.award;
    // Kategori değiştiyse önceki kazanan geçersiz olabilir; temizlenir.
    final keepWinner = award != null && award.categoryId == _categoryId;
    Navigator.pop(
      context,
      Award(
        id: award?.id ?? '',
        editionId: widget.editionId,
        name: _nameController.text.trim(),
        categoryId: _categoryId,
        winnerSubmissionId: keepWinner ? award.winnerSubmissionId : null,
        winnerFilmTitle: keepWinner ? award.winnerFilmTitle : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.award == null;
    return AlertDialog(
      title: Text(isNew ? 'Yeni ödül' : 'Ödülü düzenle'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Ödül adı',
                hintText: 'Örn. En İyi Kurmaca',
              ),
              validator: (value) =>
                  Validators.requiredText(value, field: 'Ödül adı'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Genel (tüm kategoriler)'),
                ),
                ...widget.categories.map(
                  (category) => DropdownMenuItem<String?>(
                    value: category.id,
                    child: Text(category.name),
                  ),
                ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
          ],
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