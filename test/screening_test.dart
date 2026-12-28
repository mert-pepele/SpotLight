import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/submission_models.dart';
import 'package:spotlight/services/screening_service.dart';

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
    submissionEnd: DateTime(2027, 1, 31),
    festivalStart: DateTime(2027, 3, 1),
    festivalEnd: DateTime(2027, 3, 7),
    createdBy: 'admin',
  );
}

String? _validate({
  SubmissionStatus submissionStatus = SubmissionStatus.submitted,
  EditionStatus editionStatus = EditionStatus.screening,
  required SubmissionStatus decision,
  String? note,
}) {
  return ScreeningService.validateDecision(
    submission: _submission(submissionStatus),
    edition: _edition(editionStatus),
    decision: decision,
    note: note,
  );
}

void main() {
  group('Ön eleme kararı (BR-07)', () {
    test('Seçkiye alma notsuz yapılabilir', () {
      expect(_validate(decision: SubmissionStatus.shortlisted), isNull);
    });

    test('Reddetme kararında not zorunludur', () {
      expect(_validate(decision: SubmissionStatus.rejected), isNotNull);
      expect(_validate(decision: SubmissionStatus.rejected, note: '  '), isNotNull);
    });

    test('Notlu reddetme kabul edilir', () {
      expect(
        _validate(decision: SubmissionStatus.rejected, note: 'Ses kalitesi düşük.'),
        isNull,
      );
    });

    test('Taslak başvuruya karar verilemez', () {
      expect(
        _validate(
          submissionStatus: SubmissionStatus.draft,
          decision: SubmissionStatus.shortlisted,
        ),
        isNotNull,
      );
    });

    test('Dönem ön elemede değilse karar verilemez', () {
      expect(
        _validate(
          editionStatus: EditionStatus.open,
          decision: SubmissionStatus.shortlisted,
        ),
        isNotNull,
      );
    });

    test('Karar yalnızca seçkiye alma veya reddetme olabilir', () {
      expect(_validate(decision: SubmissionStatus.withdrawn), isNotNull);
    });
  });
}