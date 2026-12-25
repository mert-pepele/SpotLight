import 'package:flutter/material.dart';

import '../../widgets/state_views.dart';

/// Henüz geliştirilmemiş ekranlar için yer tutucu.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.plannedIn,
  });

  final String title;
  final String plannedIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyView(
        icon: Icons.construction_outlined,
        message: 'Bu ekran $plannedIn adımında geliştirilecek.',
      ),
    );
  }
}