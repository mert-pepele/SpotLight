import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/core/utils/date_utils.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/program_models.dart';
import 'package:spotlight/services/program_service.dart';

Screening _screening(
  String id,
  String venueId,
  DateTime start, {
  int minutes = 60,
}) {
  return Screening(
    id: id,
    editionId: 'e1',
    filmId: 'film_$id',
    filmTitle: 'Film $id',
    venueId: venueId,
    venueName: 'Salon $venueId',
    startTime: start,
    durationMinutes: minutes,
  );
}

final _edition = Edition(
  id: 'e1',
  festivalId: 'fest1',
  festivalName: 'SpotLight',
  year: 2027,
  title: 'SpotLight 2027',
  status: EditionStatus.completed,
  submissionStart: DateTime(2026, 12, 1),
  submissionEnd: DateTime(2027, 1, 31),
  festivalStart: DateTime(2027, 3, 1),
  festivalEnd: DateTime(2027, 3, 7, 23, 59),
  createdBy: 'admin',
);

String? _validate(Screening candidate, List<Screening> existing) {
  return ProgramService.validateScreening(
    candidate,
    edition: _edition,
    existing: existing,
  );
}

void main() {
  final existing = [_screening('s1', 'v1', DateTime(2027, 3, 2, 19))];

  group('Gösterim planlama (BR-12)', () {
    test('Festival içinde ve çakışmasız gösterim kabul edilir', () {
      final candidate = _screening('', 'v1', DateTime(2027, 3, 2, 21));
      expect(_validate(candidate, existing), isNull);
    });

    test('Festival tarihleri dışındaki gösterim reddedilir', () {
      final candidate = _screening('', 'v1', DateTime(2027, 3, 10, 19));
      expect(_validate(candidate, existing), isNotNull);
    });

    test('Aynı salonda çakışan gösterim reddedilir', () {
      final candidate = _screening('', 'v1', DateTime(2027, 3, 2, 19, 30));
      expect(_validate(candidate, existing), isNotNull);
    });

    test('Başka salonda aynı saatte gösterim kabul edilir', () {
      final candidate = _screening('', 'v2', DateTime(2027, 3, 2, 19));
      expect(_validate(candidate, existing), isNull);
    });

    test('Düzenlenen gösterim kendisiyle çakışmaz', () {
      final candidate = _screening('s1', 'v1', DateTime(2027, 3, 2, 19, 15));
      expect(_validate(candidate, existing), isNull);
    });
  });

  test('Saat iki haneli biçimde gösterilir', () {
    expect(formatTime(DateTime(2027, 3, 1, 9, 5)), '09:05');
  });
}