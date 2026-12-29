import 'package:flutter/material.dart';

/// 1–10 arası kriter puanı. onChanged boşsa salt okunurdur.
class ScoreSlider extends StatelessWidget {
  const ScoreSlider({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final callback = onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
            Text(
              '$value / 10',
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: 1,
          max: 10,
          divisions: 9,
          label: '$value',
          onChanged:
              callback == null ? null : (newValue) => callback(newValue.round()),
        ),
      ],
    );
  }
}