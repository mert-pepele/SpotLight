import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/jury_models.dart';
import 'package:spotlight/models/submission_models.dart';
import 'package:spotlight/services/award_service.dart';

Submission _submission(
  String id, {
  String categoryId = 'c1',
  SubmissionStatus status = SubmissionStatus.shortlisted,
}) {
  return Submission(
    id: id,
    filmId: 'film_$id',
    filmTitle: 'Film $id',
    ownerId: 'u1',
    editionId: 'e1',
    editionTitle: 'SpotLight 2027',
    categoryId: categoryId,
    categoryName: categoryId,
    status: status,
  );
}

/// Beş kriteri de aynı değerde olan puan (ortalaması = value).
Score _score(String submissionId, String juryId, int value) {
  return Score(
    id: '${submissionId}_$juryId',
    submissionId: submissionId,
    editionId: 'e1',
    categoryId: 'c1',
    juryId: juryId,
    story: value,
    direction: value,
    cinematography: value,
    sound: value,
    impact: value,
  );
}

const _categoryAward = Award(id: 'a1', editionId: 'e1', name: 'En İyi Kurmaca', categoryId: 'c1');
const _generalAward = Award(id: 'a2', editionId: 'e1', name: 'Jüri Özel Ödülü');

Edition _edition(EditionStatus status) {
  return Edition(
    id: 'e1',
    festivalId: 'fest1',
    festivalName: 'SpotLight',
    year: 2027,
    title: 'SpotLight 2027',
    status: status,
    submissionStart: DateTime(2026, 12, 1),
    submissionEnd: DateTime(2027, 1, 31),
    festivalStart: DateTime(2027, 3, 1),
    festivalEnd: DateTime(2027, 3, 7),
    createdBy: 'admin',
  );
}

void main() {
  test('Sıralama jüri ortalamasına göre büyükten küçüğe yapılır', () {
    final ranking = AwardService.buildRanking(
      [_submission('s1'), _submission('s2'), _submission('s3')],
      [_score('s1', 'j1', 8), _score('s1', 'j2', 6), _score('s2', 'j1', 9)],
    );

    expect(ranking.map((entry) => entry.submission.id), ['s2', 's1', 's3']);
    expect(ranking[1].average, 7.0);
    expect(ranking[1].juryCount, 2);
    expect(ranking[2].juryCount, 0);
  });

  group('Kazanan seçimi (BR-11)', () {
    test('Seçkideki ve aynı kategorideki film kazanabilir', () {
      expect(AwardService.validateWinner(_categoryAward, _submission('s1')), isNull);
    });

    test('Reddedilmiş film kazanamaz', () {
      expect(
        AwardService.validateWinner(
          _categoryAward,
          _submission('s1', status: SubmissionStatus.rejected),
        ),
        isNotNull,
      );
    });

    test('Kategori ödülünü başka kategorideki film kazanamaz', () {
      expect(
        AwardService.validateWinner(_categoryAward, _submission('s1', categoryId: 'c2')),
        isNotNull,
      );
    });

    test('Genel ödülü her kategoriden film kazanabilir', () {
      expect(
        AwardService.validateWinner(_generalAward, _submission('s1', categoryId: 'c2')),
        isNull,
      );
    });
  });

  test('Tamamlanmış dönemde ödüller değiştirilemez', () {
    expect(AwardService.canEditAwards(_edition(EditionStatus.completed)), isFalse);
    expect(AwardService.canEditAwards(_edition(EditionStatus.judging)), isTrue);
  });
}