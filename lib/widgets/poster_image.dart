import 'package:flutter/material.dart';

/// Film posteri. Bağlantı yoksa veya yüklenemezse yer tutucu gösterir.
class PosterImage extends StatelessWidget {
  const PosterImage({super.key, this.url, this.borderRadius = 8});

  final String? url;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.movie_outlined, color: theme.colorScheme.outline),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: url == null
          ? placeholder
          : Image.network(
              url!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}