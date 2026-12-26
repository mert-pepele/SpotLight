import 'package:flutter/material.dart';

import '../core/constants/statuses.dart';

/// Durumları renkli etiket olarak gösterir.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  factory StatusChip.edition(EditionStatus status) {
    final color = switch (status) {
      EditionStatus.draft => Colors.grey.shade700,
      EditionStatus.open => Colors.green.shade700,
      EditionStatus.screening => Colors.blue.shade700,
      EditionStatus.judging => Colors.purple.shade700,
      EditionStatus.completed => Colors.orange.shade800,
    };
    return StatusChip(label: status.label, color: color);
  }

  factory StatusChip.submission(SubmissionStatus status) {
    final color = switch (status) {
      SubmissionStatus.draft => Colors.grey.shade700,
      SubmissionStatus.submitted => Colors.blue.shade700,
      SubmissionStatus.withdrawn => Colors.grey.shade600,
      SubmissionStatus.shortlisted => Colors.green.shade700,
      SubmissionStatus.rejected => Colors.red.shade700,
    };
    return StatusChip(label: status.label, color: color);
  }

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}