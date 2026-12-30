import 'package:flutter/material.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/validators.dart';
import '../models/festival_models.dart';
import '../models/film_models.dart';
import '../models/program_models.dart';

// ---------- Mekan ----------

Future<Venue?> showVenueEditorDialog(BuildContext context, {Venue? venue}) {
  return showDialog<Venue>(
    context: context,
    builder: (_) => _VenueEditorDialog(venue: venue),
  );
}

class _VenueEditorDialog extends StatefulWidget {
  const _VenueEditorDialog({this.venue});

  final Venue? venue;

  @override
  State<_VenueEditorDialog> createState() => _VenueEditorDialogState();
}

class _VenueEditorDialogState extends State<_VenueEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.venue?.name ?? '');
  late final _addressController =
      TextEditingController(text: widget.venue?.address ?? '');
  late final _capacityController =
      TextEditingController(text: widget.venue?.capacity.toString() ?? '');

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Venue(
        id: widget.venue?.id ?? '',
        name: _nameController.text.trim(),
        address: _addressController.text.trim(),
        capacity: int.parse(_capacityController.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.venue == null ? 'Yeni mekan' : 'Mekanı düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Salon adı'),
                validator: (value) =>
                    Validators.requiredText(value, field: 'Salon adı'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Adres'),
                validator: (value) =>
                    Validators.requiredText(value, field: 'Adres'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Kapasite'),
                validator: (value) => Validators.intInRange(
                  value,
                  min: 1,
                  max: 5000,
                  field: 'Kapasite',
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

// ---------- Gösterim ----------

Future<Screening?> showScreeningEditorDialog(
  BuildContext context, {
  required Edition edition,
  required List<Film> films,
  required List<Venue> venues,
  Screening? screening,
}) {
  return showDialog<Screening>(
    context: context,
    builder: (_) => _ScreeningEditorDialog(
      edition: edition,
      films: films,
      venues: venues,
      screening: screening,
    ),
  );
}

class _ScreeningEditorDialog extends StatefulWidget {
  const _ScreeningEditorDialog({
    required this.edition,
    required this.films,
    required this.venues,
    this.screening,
  });

  final Edition edition;
  final List<Film> films;
  final List<Venue> venues;
  final Screening? screening;

  @override
  State<_ScreeningEditorDialog> createState() => _ScreeningEditorDialogState();
}

class _ScreeningEditorDialogState extends State<_ScreeningEditorDialog> {
  final _formKey = GlobalKey<FormState>();

  late String? _filmId = widget.films
          .any((film) => film.id == widget.screening?.filmId)
      ? widget.screening!.filmId
      : null;
  late String? _venueId = widget.venues
          .any((venue) => venue.id == widget.screening?.venueId)
      ? widget.screening!.venueId
      : null;
  late DateTime _date = widget.screening?.startTime ?? widget.edition.festivalStart;
  late TimeOfDay _time = widget.screening == null
      ? const TimeOfDay(hour: 19, minute: 0)
      : TimeOfDay.fromDateTime(widget.screening!.startTime);

  DateTime get _firstDay => DateTime(
        widget.edition.festivalStart.year,
        widget.edition.festivalStart.month,
        widget.edition.festivalStart.day,
      );

  DateTime get _lastDay => DateTime(
        widget.edition.festivalEnd.year,
        widget.edition.festivalEnd.month,
        widget.edition.festivalEnd.day,
      );

  Film? get _selectedFilm =>
      widget.films.where((film) => film.id == _filmId).firstOrNull;

  String _formatTimeOfDay(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    var initial = DateTime(_date.year, _date.month, _date.day);
    if (initial.isBefore(_firstDay)) initial = _firstDay;
    if (initial.isAfter(_lastDay)) initial = _lastDay;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _firstDay,
      lastDate: _lastDay,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final film = _selectedFilm!;
    final venue = widget.venues.firstWhere((item) => item.id == _venueId);
    Navigator.pop(
      context,
      Screening(
        id: widget.screening?.id ?? '',
        editionId: widget.edition.id,
        filmId: film.id,
        filmTitle: film.title,
        venueId: venue.id,
        venueName: venue.name,
        startTime: DateTime(
          _date.year,
          _date.month,
          _date.day,
          _time.hour,
          _time.minute,
        ),
        durationMinutes: film.durationMinutes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final film = _selectedFilm;
    return AlertDialog(
      title: Text(widget.screening == null ? 'Yeni gösterim' : 'Gösterimi düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _filmId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Film'),
                items: widget.films
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(
                          item.title,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _filmId = value),
                validator: (value) => value == null ? 'Film seçin.' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _venueId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Salon'),
                items: widget.venues
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(item.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _venueId = value),
                validator: (value) => value == null ? 'Salon seçin.' : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Tarih: ${formatDate(_date)}'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule_outlined),
                label: Text('Saat: ${_formatTimeOfDay(_time)}'),
              ),
              const SizedBox(height: 12),
              Text(
                film == null
                    ? 'Süre filmden alınır.'
                    : 'Süre: ${film.durationMinutes} dk (filmden alınır)',
                style: Theme.of(context).textTheme.bodySmall,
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