import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/roles.dart';
import 'package:spotlight/core/constants/seed_data.dart';
import 'package:spotlight/screens/home/app_menu.dart';

List<String> _titlesFor(String role, {MenuGroup? group}) {
  final permissions = SeedData.roles[role]!['permissions']! as List<String>;
  return visibleMenuItems(permissions.contains)
      .where((item) => group == null || item.group == group)
      .map((item) => item.title)
      .toList();
}

void main() {
  test('Yapımcı Filmlerim ve Başvurularım menülerini görür', () {
    final titles = _titlesFor(AppRoles.filmmaker);
    expect(titles, containsAll(['Filmlerim', 'Başvurularım']));
    expect(titles, isNot(contains('Jüri Atama')));
  });

  test('İzleyici yönetim menülerini görmez', () {
    expect(_titlesFor(AppRoles.viewer, group: MenuGroup.management), isEmpty);
    expect(_titlesFor(AppRoles.viewer), contains('Festival Dönemleri'));
  });

  test('Admin kullanıcı ve rol yönetimini görür, puanlamayı görmez', () {
    final titles = _titlesFor(AppRoles.admin);
    expect(titles, containsAll(['Kullanıcı Yönetimi', 'Rol ve Yetki Yönetimi']));
    expect(titles, isNot(contains('Jüri Değerlendirme')));
  });

  test('Jüri yönetimde yalnızca Jüri Değerlendirme menüsünü görür', () {
    expect(
      _titlesFor(AppRoles.jury, group: MenuGroup.management),
      ['Jüri Değerlendirme'],
    );
  });
}