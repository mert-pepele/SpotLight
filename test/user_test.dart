import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/roles.dart';
import 'package:spotlight/models/user_models.dart';
import 'package:spotlight/services/user_service.dart';

AppUser _user(
  String id,
  String name,
  String email,
  String role, {
  bool active = true,
}) {
  return AppUser(
    id: id,
    fullName: name,
    email: email,
    role: role,
    isActive: active,
  );
}

void main() {
  final users = [
    _user('u1', 'Mert Pepele', 'mert@ornek.com', AppRoles.admin),
    _user('u2', 'Ayşe Yılmaz', 'ayse@ornek.com', AppRoles.jury),
    _user('u3', 'İlker Demir', 'ilker@ornek.com', AppRoles.viewer, active: false),
  ];

  group('Rol değişikliği (BR-13)', () {
    test('Admin kendi rolünü değiştiremez', () {
      expect(
        UserService.validateRoleChange(
          actorId: 'u1',
          target: users[0],
          newRole: AppRoles.jury,
        ),
        isNotNull,
      );
    });

    test('Geçersiz rol reddedilir', () {
      expect(
        UserService.validateRoleChange(
          actorId: 'u1',
          target: users[1],
          newRole: 'superuser',
        ),
        isNotNull,
      );
    });

    test('Başka kullanıcının rolü değiştirilebilir', () {
      expect(
        UserService.validateRoleChange(
          actorId: 'u1',
          target: users[1],
          newRole: AppRoles.director,
        ),
        isNull,
      );
    });
  });

  test('Kullanıcılar ad veya e-postaya göre aranır', () {
    expect(
      UserService.filterUsers(users, query: 'İLKER').map((user) => user.id),
      ['u3'],
    );
    expect(
      UserService.filterUsers(users, query: 'ayse@').map((user) => user.id),
      ['u2'],
    );
  });

  test('Rol filtresi uygulanır', () {
    expect(
      UserService.filterUsers(users, role: AppRoles.jury).map((user) => user.id),
      ['u2'],
    );
  });
}