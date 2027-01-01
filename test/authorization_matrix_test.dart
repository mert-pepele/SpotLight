import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/roles.dart';
import 'package:spotlight/core/constants/seed_data.dart';
import 'package:spotlight/screens/home/app_menu.dart';

List<String> _titlesFor(String role, MenuGroup group) {
  final permissions = SeedData.roles[role]!['permissions']! as List<String>;
  return visibleMenuItems(permissions.contains)
      .where((item) => item.group == group)
      .map((item) => item.title)
      .toList();
}

const _everyone = [
  'Festival Dönemleri',
  'Gösterim Programı',
  'Keşfet',
  'Favorilerim',
];

const _account = ['Bildirimler', 'Profil', 'Ayarlar'];

void main() {
  group('Rol – ekran erişim matrisi (docs/06 §2)', () {
    final expected = <String, ({List<String> general, List<String> management})>{
      AppRoles.admin: (
        general: _everyone,
        management: [
          'Ön Eleme Kuyruğu',
          'Jüri Atama',
          'Ödül Yönetimi',
          'Mekan Yönetimi',
          'İstatistikler',
          'Kullanıcı Yönetimi',
          'Rol ve Yetki Yönetimi',
        ],
      ),
      AppRoles.director: (
        general: _everyone,
        management: [
          'Ön Eleme Kuyruğu',
          'Jüri Atama',
          'Ödül Yönetimi',
          'Mekan Yönetimi',
          'İstatistikler',
        ],
      ),
      AppRoles.screener: (
        general: _everyone,
        management: ['Ön Eleme Kuyruğu'],
      ),
      AppRoles.jury: (
        general: _everyone,
        management: ['Jüri Değerlendirme'],
      ),
      AppRoles.filmmaker: (
        general: [..._everyone, 'Filmlerim', 'Başvurularım'],
        management: [],
      ),
      AppRoles.viewer: (
        general: _everyone,
        management: [],
      ),
    };

    for (final entry in expected.entries) {
      test('${AppRoles.label(entry.key)} yalnızca yetkili olduğu ekranları görür', () {
        expect(_titlesFor(entry.key, MenuGroup.general), entry.value.general);
        expect(
          _titlesFor(entry.key, MenuGroup.management),
          entry.value.management,
        );
        expect(_titlesFor(entry.key, MenuGroup.account), _account);
      });
    }
  });

  test('Menüdeki her ekran yazılmıştır', () {
    final missing = appMenuItems
        .where((item) => item.builder == null)
        .map((item) => item.title);
    expect(missing, isEmpty);
  });

  test('Menüdeki her yetki tanımlı bir yetki kodudur', () {
    for (final item in appMenuItems.where((item) => item.permission != null)) {
      expect(
        SeedData.permissions.containsKey(item.permission),
        isTrue,
        reason: item.title,
      );
    }
  });
}