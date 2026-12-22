import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/screens/auth/login_screen.dart';
import 'package:spotlight/screens/auth/register_screen.dart';

Widget _wrap(Widget child) => MaterialApp(home: child);

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final finder = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
}

void main() {
  testWidgets('Giriş formu boş gönderilince hata mesajları görünür',
      (tester) async {
    await tester.pumpWidget(_wrap(const LoginScreen()));
    await _tapText(tester, 'Giriş yap');
    await tester.pump();

    expect(find.text('E-posta zorunludur.'), findsOneWidget);
    expect(find.text('Şifre zorunludur.'), findsOneWidget);
  });

  testWidgets('Giriş ekranından kayıt ekranına geçilir', (tester) async {
    await tester.pumpWidget(_wrap(const LoginScreen()));
    await _tapText(tester, 'Hesabın yok mu? Kayıt ol');
    await tester.pumpAndSettle();

    expect(find.text('Hesap oluştur'), findsOneWidget);
  });

  testWidgets('Kayıt formunda şifreler eşleşmezse hata verir', (tester) async {
    await tester.pumpWidget(_wrap(const RegisterScreen()));
    await _enter(tester, 'Ad soyad', 'Mert');
    await _enter(tester, 'E-posta', 'mert@ornek.com');
    await _enter(tester, 'Şifre', '123456');
    await _enter(tester, 'Şifre (tekrar)', '654321');
    await _tapText(tester, 'Kayıt ol');
    await tester.pump();

    expect(find.text('Şifreler eşleşmiyor.'), findsOneWidget);
  });

  testWidgets('Kayıtta yalnızca İzleyici ve Yapımcı seçilebilir (BR-01)',
      (tester) async {
    await tester.pumpWidget(_wrap(const RegisterScreen()));

    expect(find.text('İzleyici'), findsOneWidget);
    expect(find.text('Yapımcı'), findsOneWidget);
    expect(find.text('Jüri'), findsNothing);
    expect(find.text('Admin'), findsNothing);
  });
}