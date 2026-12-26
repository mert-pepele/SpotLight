import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/screens/film/film_form_screen.dart';
import 'package:spotlight/widgets/poster_image.dart';

Future<void> _tapSave(WidgetTester tester) async {
  final button = find.text('Filmi kaydet');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

void main() {
  testWidgets('Film formu boş kaydedilince zorunlu alan hataları görünür',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FilmFormScreen()));
    await _tapSave(tester);

    expect(find.text('Film adı zorunludur.'), findsOneWidget);
    expect(find.text('Özet zorunludur.'), findsOneWidget);
    expect(find.text('Bağlantı zorunludur.'), findsOneWidget);
  });

  testWidgets('Geçersiz video bağlantısı reddedilir', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FilmFormScreen()));
    final field = find.widgetWithText(TextFormField, 'Video bağlantısı');
    await tester.ensureVisible(field);
    await tester.enterText(field, 'vimeo.com/123');
    await _tapSave(tester);

    expect(
      find.text('Geçerli bir bağlantı girin (https://...).'),
      findsOneWidget,
    );
  });

  testWidgets('Poster yoksa yer tutucu simge gösterilir', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 100, height: 150, child: PosterImage()),
        ),
      ),
    );

    expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
  });
}