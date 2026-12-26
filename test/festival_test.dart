import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/services/festival_service.dart';
import 'package:spotlight/widgets/confirm_dialog.dart';
import 'package:spotlight/widgets/status_chip.dart';

String? _validate(DateTime a, DateTime b, DateTime c, DateTime d) {
  return FestivalService.validateDates(
    submissionStart: a,
    submissionEnd: b,
    festivalStart: c,
    festivalEnd: d,
  );
}

void main() {
  group('Dönem tarih doğrulaması', () {
    test('Tutarlı tarihler kabul edilir', () {
      expect(
        _validate(
          DateTime(2027, 1, 1),
          DateTime(2027, 2, 1),
          DateTime(2027, 3, 1),
          DateTime(2027, 3, 7),
        ),
        isNull,
      );
    });

    test('Başvuru bitişi başlangıçtan önce olamaz', () {
      expect(
        _validate(
          DateTime(2027, 2, 1),
          DateTime(2027, 1, 1),
          DateTime(2027, 3, 1),
          DateTime(2027, 3, 7),
        ),
        isNotNull,
      );
    });

    test('Başvurular festival başlamadan kapanmalıdır', () {
      expect(
        _validate(
          DateTime(2027, 1, 1),
          DateTime(2027, 3, 5),
          DateTime(2027, 3, 1),
          DateTime(2027, 3, 7),
        ),
        isNotNull,
      );
    });
  });

  testWidgets('Dönem durumu Türkçe etiketle gösterilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: StatusChip.edition(EditionStatus.open))),
    );
    expect(find.text('Başvuruya açık'), findsOneWidget);
  });

  testWidgets('Onay diyaloğu onaylanınca true döner', (tester) async {
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showConfirmDialog(
                  context,
                  title: 'Silinsin mi?',
                  message: 'Emin misin?',
                  confirmLabel: 'Sil',
                );
              },
              child: const Text('Aç'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
  });
}