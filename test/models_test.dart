import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/film_models.dart';
import 'package:spotlight/models/jury_models.dart';
import 'package:spotlight/models/program_models.dart';
import 'package:spotlight/models/submission_models.dart';
import 'package:spotlight/models/user_models.dart';

Screening _screening(String id, String venueId, int hour, int minutes) {
  return Screening(
    id: id,
    editionId: 'e1',
    filmId: 'f$id',
    filmTitle: 'Film $id',
    venueId: venueId,
    venueName: 'Salon',
    startTime: DateTime(2027, 5, 1, hour),
    durationMinutes: minutes,
  );
}

void main() {
  group('Durumlar', () {
    test('Bilinmeyen dönem durumu taslak kabul edilir', () {
      expect(EditionStatus.fromValue('yok'), EditionStatus.draft);
    });

    test('Dönem durumu yalnızca ileri gider', () {
      expect(EditionStatus.draft.next, EditionStatus.open);
      expect(EditionStatus.judging.next, EditionStatus.completed);
      expect(EditionStatus.completed.next, isNull);
    });

    test('Başvuru durumu metinden okunur', () {
      expect(SubmissionStatus.fromValue('shortlisted'), SubmissionStatus.shortlisted);
    });
  });

  group('Belirleyici kimlikler', () {
    test('Başvuru kimliği film ve dönemden üretilir (DI-01)', () {
      expect(Submission.buildId('film1', 'ed1'), 'film1_ed1');
    });

    test('Puan kimliği başvuru ve jüriden üretilir (DI-03)', () {
      expect(Score.buildId('sub1', 'jury1'), 'sub1_jury1');
    });
  });

  test('Film fromMap ve toMap aynı veriyi korur', () {
    const map = <String, dynamic>{
      'ownerId': 'u1',
      'ownerName': 'Mert',
      'title': 'Son Kare',
      'synopsis': 'Kısa bir özet',
      'durationMinutes': 14,
      'productionYear': 2026,
      'language': 'Türkçe',
      'genre': 'Dram',
      'videoUrl': 'https://vimeo.com/1',
      'isPublic': false,
      'posterUrl': null,
    };
    final film = Film.fromMap('f1', map);
    expect(film.id, 'f1');
    expect(film.toMap(), map);
  });

  test('Eksik alanlı kullanıcı varsayılan değerlerle okunur', () {
    final user = AppUser.fromMap('u1', <String, dynamic>{});
    expect(user.fullName, '');
    expect(user.isActive, isTrue);
    expect(user.notificationsEnabled, isTrue);
  });

  test('Jüri puan ortalaması beş kriterden hesaplanır', () {
    const score = Score(
      id: 's1',
      submissionId: 'sub1',
      editionId: 'e1',
      categoryId: 'c1',
      juryId: 'j1',
      story: 8,
      direction: 6,
      cinematography: 7,
      sound: 9,
      impact: 10,
    );
    expect(score.average, 8.0);
  });

  test('Dönem yalnızca açıkken ve süre dolmadan başvuru alır (BR-03)', () {
    final edition = Edition(
      id: 'e1',
      festivalId: 'f1',
      festivalName: 'SpotLight',
      year: 2027,
      title: 'SpotLight 2027',
      status: EditionStatus.open,
      submissionStart: DateTime(2027, 1, 1),
      submissionEnd: DateTime(2027, 3, 1),
      festivalStart: DateTime(2027, 5, 1),
      festivalEnd: DateTime(2027, 5, 7),
      createdBy: 'u1',
    );
    expect(edition.acceptsSubmissionsAt(DateTime(2027, 2, 1)), isTrue);
    expect(edition.acceptsSubmissionsAt(DateTime(2027, 4, 1)), isFalse);
  });

  group('Gösterim çakışması (BR-12)', () {
    test('Aynı salonda kesişen gösterimler çakışır', () {
      final first = _screening('1', 'v1', 14, 90);
      final second = _screening('2', 'v1', 15, 30);
      expect(first.overlapsWith(second), isTrue);
    });

    test('Farklı salonlardaki gösterimler çakışmaz', () {
      final first = _screening('1', 'v1', 14, 90);
      final second = _screening('2', 'v2', 14, 90);
      expect(first.overlapsWith(second), isFalse);
    });

    test('Biri bitince başlayan gösterim çakışmaz', () {
      final first = _screening('1', 'v1', 14, 60);
      final second = _screening('2', 'v1', 15, 60);
      expect(first.overlapsWith(second), isFalse);
    });
  });
}