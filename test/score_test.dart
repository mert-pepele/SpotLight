import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/jury_models.dart';
import 'package:spotlight/services/score_service.dart';
import 'package:spotlight/widgets/score_slider.dart';

Score _score({int story = 8}) {
  return Score(
    id: 'sub1_j1',
    submissionId: 'sub1',
    editionId: 'e1',
    categoryId: 'c1',
    juryId: 'j1',
    story: story,
    direction: 7,
    cinematography: 6,
    sound: 9,
    impact: 10,
  );
}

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
  group('Puan doğrulama (BR-09, DI-10)', () {
    test('Jüri aşamasında geçerli puan kabul edilir', () {
      expect(
        ScoreService.validateScore(_score(), _edition(EditionStatus.judging)),
        isNull,
      );
    });

    test('Jüri aşaması dışında puan verilemez', () {
      expect(
        ScoreService.validateScore(_score(), _edition(EditionStatus.screening)),
        isNotNull,
      );
      expect(
        ScoreService.validateScore(_score(), _edition(EditionStatus.completed)),
        isNotNull,
      );
    });

    test('1–10 aralığı dışındaki puan reddedilir', () {
      expect(
        ScoreService.validateScore(_score(story: 11), _edition(EditionStatus.judging)),
        isNotNull,
      );
      expect(
        ScoreService.validateScore(_score(story: 0), _edition(EditionStatus.judging)),
        isNotNull,
      );
    });
  });

  testWidgets('Puan kaydırıcısı etiket ve değeri gösterir', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ScoreSlider(label: 'Hikâye', value: 7)),
      ),
    );

    expect(find.text('Hikâye'), findsOneWidget);
    expect(find.text('7 / 10'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
  });
}