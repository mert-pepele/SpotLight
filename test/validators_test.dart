import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/utils/validators.dart';

void main() {
  test('Boş zorunlu alan hata verir', () {
    expect(Validators.requiredText('  ', field: 'Film adı'), 'Film adı zorunludur.');
    expect(Validators.requiredText('Son Kare'), isNull);
  });

  test('E-posta biçimi kontrol edilir', () {
    expect(Validators.email('mert@ornek.com'), isNull);
    expect(Validators.email('mert.ornek.com'), isNotNull);
  });

  test('Şifre en az 6 karakter olmalıdır', () {
    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });

  test('Bağlantı http veya https ile başlamalıdır', () {
    expect(Validators.url('https://vimeo.com/123'), isNull);
    expect(Validators.url('vimeo.com/123'), isNotNull);
    expect(Validators.url('', isRequired: false), isNull);
    expect(Validators.url('', isRequired: true), isNotNull);
  });

  test('Puan 1 ile 10 arasında olmalıdır', () {
    expect(Validators.intInRange('7', min: 1, max: 10), isNull);
    expect(Validators.intInRange('11', min: 1, max: 10), isNotNull);
    expect(Validators.intInRange('abc', min: 1, max: 10), isNotNull);
  });
}