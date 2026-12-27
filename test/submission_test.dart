import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/submission_models.dart';
import 'package:spotlight/services/submission_service.dart';
import 'package:spotlight/widgets/status_chip.dart';

FilmCategory _category(int maxMinutes) {
  return FilmCategory(
    id: 'c1',
    editionId: 'e1',
    name: 'Kurmaca',
    maxDurationMinutes: maxMinutes,
  );
}

Submission _submission(SubmissionStatus status) {
  return Submission(
    id: 'f1_e1',
    filmId: 'f1',
    filmTitle: 'Son Kare',
    ownerId: 'u1',
    editionId: 'e1',
    editionTitle: 'SpotLight 2027',
    categoryId: 'c1',
    categoryName: 'Kurmaca',
    status: status,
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
    submissionEnd: DateTime(2027, 1, 31, 23, 59),
    festivalStart: DateTime(2027, 3, 1),
    festivalEnd: DateTime(2027, 3, 7),
    createdBy: 'admin',
  );
}

void main() {
  group('Kategori süre sınırı', () {
    test('Sınırın altındaki film kabul edilir', () {
      expect(SubmissionService.validateCategoryFit(14, _category(30)), isNull);
    });

    test('Sınırı aşan film reddedilir', () {
      expect(SubmissionService.validateCategoryFit(45, _category(30)), isNotNull);
    });
  });

  group('Başvuru gönderme (BR-03, BR-05)', () {
    final beforeDeadline = DateTime(2027, 1, 15);

    test('Açık dönemde taslak gönderilebilir', () {
      expect(
        SubmissionService.validateSubmit(
          _submission(SubmissionStatus.draft),
          _edition(EditionStatus.open),
          beforeDeadline,
        ),
        isNull,
      );
    });

    test('Gönderilmiş başvuru tekrar gönderilemez', () {
      expect(
        SubmissionService.validateSubmit(
          _submission(SubmissionStatus.submitted),
          _edition(EditionStatus.open),
          beforeDeadline,
        ),
        isNotNull,
      );
    });

    test('Süre dolduktan sonra gönderilemez', () {
      expect(
        SubmissionService.validateSubmit(
          _submission(SubmissionStatus.draft),
          _edition(EditionStatus.open),
          DateTime(2027, 2, 5),
        ),
        isNotNull,
      );
    });

    test('Ön eleme başlamışsa gönderilemez', () {
      expect(
        SubmissionService.validateSubmit(
          _submission(SubmissionStatus.draft),
          _edition(EditionStatus.screening),
          beforeDeadline,
        ),
        isNotNull,
      );
    });
  });

  group('Geri çekme (FR-SUB-04)', () {
    test('Açık dönemde gönderilmiş başvuru geri çekilebilir', () {
      expect(
        SubmissionService.canWithdraw(
          _submission(SubmissionStatus.submitted),
          _edition(EditionStatus.open),
        ),
        isTrue,
      );
    });

    test('Ön eleme başladıktan sonra geri çekilemez', () {
      expect(
        SubmissionService.canWithdraw(
          _submission(SubmissionStatus.submitted),
          _edition(EditionStatus.screening),
        ),
        isFalse,
      );
    });

    test('Taslak geri çekilmez, silinir', () {
      expect(
        SubmissionService.canWithdraw(
          _submission(SubmissionStatus.draft),
          _edition(EditionStatus.open),
        ),
        isFalse,
      );
    });
  });

  testWidgets('Başvuru durumu Türkçe etiketle gösterilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatusChip.submission(SubmissionStatus.shortlisted),
        ),
      ),
    );
    expect(find.text('Seçkiye kaldı'), findsOneWidget);
  });
}