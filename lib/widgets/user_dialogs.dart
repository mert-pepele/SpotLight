import 'package:flutter/material.dart';

import '../core/constants/roles.dart';
import '../models/user_models.dart';

/// Kullanıcının rolünü ve aktifliğini düzenleme diyaloğu (FR-USER-04, FR-USER-05).
Future<({String role, bool isActive})?> showUserEditDialog(
  BuildContext context, {
  required AppUser user,
}) {
  return showDialog<({String role, bool isActive})>(
    context: context,
    builder: (_) => _UserEditDialog(user: user),
  );
}

class _UserEditDialog extends StatefulWidget {
  const _UserEditDialog({required this.user});

  final AppUser user;

  @override
  State<_UserEditDialog> createState() => _UserEditDialogState();
}

class _UserEditDialogState extends State<_UserEditDialog> {
  late String _role = AppRoles.all.contains(widget.user.role)
      ? widget.user.role
      : AppRoles.viewer;
  late bool _isActive = widget.user.isActive;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.user.fullName),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.user.email),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Rol'),
            items: AppRoles.all
                .map(
                  (code) => DropdownMenuItem(
                    value: code,
                    child: Text(AppRoles.label(code)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _role = value);
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hesap aktif'),
            subtitle: const Text('Pasif kullanıcı hiçbir veriye erişemez.'),
            value: _isActive,
            onChanged: (value) => setState(() => _isActive = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, (role: _role, isActive: _isActive)),
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}