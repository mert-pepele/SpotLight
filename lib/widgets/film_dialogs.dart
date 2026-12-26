import 'package:flutter/material.dart';

import '../core/utils/validators.dart';
import '../models/film_models.dart';

/// Ekip üyesi ekleme / düzenleme diyaloğu (FR-FILM-03).
Future<CrewMember?> showCrewMemberDialog(
  BuildContext context, {
  required String filmId,
  required String ownerId,
  required int order,
  CrewMember? member,
}) {
  return showDialog<CrewMember>(
    context: context,
    builder: (_) => _CrewMemberDialog(
      filmId: filmId,
      ownerId: ownerId,
      order: order,
      member: member,
    ),
  );
}

class _CrewMemberDialog extends StatefulWidget {
  const _CrewMemberDialog({
    required this.filmId,
    required this.ownerId,
    required this.order,
    this.member,
  });

  final String filmId;
  final String ownerId;
  final int order;
  final CrewMember? member;

  @override
  State<_CrewMemberDialog> createState() => _CrewMemberDialogState();
}

class _CrewMemberDialogState extends State<_CrewMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.member?.fullName ?? '');
  late final _jobController =
      TextEditingController(text: widget.member?.job ?? '');

  @override
  void dispose() {
    _nameController.dispose();
    _jobController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      CrewMember(
        id: widget.member?.id ?? '',
        filmId: widget.filmId,
        ownerId: widget.ownerId,
        fullName: _nameController.text.trim(),
        job: _jobController.text.trim(),
        order: widget.member?.order ?? widget.order,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.member == null;
    return AlertDialog(
      title: Text(isNew ? 'Ekip üyesi ekle' : 'Ekip üyesini düzenle'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Ad soyad'),
              validator: (value) =>
                  Validators.requiredText(value, field: 'Ad soyad'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _jobController,
              decoration: const InputDecoration(
                labelText: 'Görev',
                hintText: 'Yönetmen, Senarist, Görüntü Yönetmeni...',
              ),
              validator: (value) =>
                  Validators.requiredText(value, field: 'Görev'),
              onFieldSubmitted: (_) => _submit(),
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