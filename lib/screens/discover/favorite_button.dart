import 'package:flutter/material.dart';

import '../../models/film_models.dart';
import '../../services/favorite_service.dart';
import '../../services/session_service.dart';

/// Filmi favorilere ekleyen / çıkaran buton (FR-DISC-02).
/// initialValue verilmezse durumu kendisi yükler.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({
    super.key,
    required this.film,
    this.initialValue,
    this.onChanged,
  });

  final Film film;
  final bool? initialValue;
  final ValueChanged<bool>? onChanged;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late final FavoriteService _service = FavoriteService();
  bool? _isFavorite;
  bool _isBusy = false;

  String? get _uid => SessionService.instance.user?.id;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialValue;
    if (_isFavorite == null) _load();
  }

  Future<void> _load() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final value = await _service.isFavorite(userId: uid, filmId: widget.film.id);
      if (!mounted) return;
      setState(() {
        _isFavorite = value;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isFavorite = false;
      });
    }
  }

  Future<void> _toggle() async {
    final uid = _uid;
    final current = _isFavorite;
    if (uid == null || current == null) return;
    final next = !current;
    setState(() {
      _isFavorite = next;
      _isBusy = true;
    });
    try {
      if (next) {
        await _service.add(userId: uid, film: widget.film);
      } else {
        await _service.remove(userId: uid, filmId: widget.film.id);
      }
      widget.onChanged?.call(next);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isFavorite = current;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Favori güncellenemedi: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = _isFavorite ?? false;
    return IconButton(
      tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
      onPressed: _isFavorite == null || _isBusy ? null : _toggle,
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red.shade400 : null,
      ),
    );
  }
}