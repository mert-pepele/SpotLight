import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/roles.dart';
import 'package:spotlight/core/constants/seed_data.dart';

void main() {
  test('Her rol için tanım vardır', () {
    expect(SeedData.roles.keys.toSet(), AppRoles.all.toSet());
  });

  test('Katalogda 17 yetki vardır', () {
    expect(SeedData.permissions.length, 17);
  });

  test('Rollerdeki her yetki katalogda tanımlıdır', () {
    for (final role in SeedData.roles.values) {
      final permissions = role['permissions']! as List<String>;
      for (final code in permissions) {
        expect(SeedData.permissions.containsKey(code), isTrue, reason: code);
      }
    }
  });

  test('Yalnızca İzleyici ve Yapımcı kayıtta seçilebilir (BR-01)', () {
    final selfRegister = SeedData.roles.entries
        .where((entry) => entry.value['selfRegister'] == true)
        .map((entry) => entry.key)
        .toSet();
    expect(selfRegister, AppRoles.selfRegister.toSet());
  });
}