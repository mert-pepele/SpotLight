import '../core/utils/map_utils.dart';

/// users koleksiyonu. Doküman kimliği Firebase Auth uid'dir.
class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
    this.bio,
    this.city,
    this.notificationsEnabled = true,
    this.darkMode = false,
    this.createdAt,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      fullName: readString(map, 'fullName'),
      email: readString(map, 'email'),
      role: readString(map, 'role'),
      isActive: readBool(map, 'isActive', fallback: true),
      bio: readOptionalString(map, 'bio'),
      city: readOptionalString(map, 'city'),
      notificationsEnabled:
          readBool(map, 'notificationsEnabled', fallback: true),
      darkMode: readBool(map, 'darkMode'),
      createdAt: readDate(map, 'createdAt'),
    );
  }

  final String id;
  final String fullName;
  final String email;
  final String role;
  final bool isActive;
  final String? bio;
  final String? city;
  final bool notificationsEnabled;
  final bool darkMode;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'role': role,
      'isActive': isActive,
      'bio': bio,
      'city': city,
      'notificationsEnabled': notificationsEnabled,
      'darkMode': darkMode,
    };
  }

  AppUser copyWith({
    String? fullName,
    String? role,
    bool? isActive,
    String? bio,
    String? city,
    bool? notificationsEnabled,
    bool? darkMode,
  }) {
    return AppUser(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      bio: bio ?? this.bio,
      city: city ?? this.city,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkMode: darkMode ?? this.darkMode,
      createdAt: createdAt,
    );
  }
}

/// roles koleksiyonu. Doküman kimliği rol kodudur (admin, director ...).
class Role {
  const Role({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
    required this.selfRegister,
    required this.order,
  });

  factory Role.fromMap(String id, Map<String, dynamic> map) {
    return Role(
      id: id,
      name: readString(map, 'name'),
      description: readString(map, 'description'),
      permissions: readStringList(map, 'permissions'),
      selfRegister: readBool(map, 'selfRegister'),
      order: readInt(map, 'order'),
    );
  }

  final String id;
  final String name;
  final String description;
  final List<String> permissions;
  final bool selfRegister;
  final int order;

  bool hasPermission(String code) => permissions.contains(code);

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'permissions': permissions,
      'selfRegister': selfRegister,
      'order': order,
    };
  }
}

/// permissions koleksiyonu. Doküman kimliği yetki kodudur (edition.manage ...).
class AppPermission {
  const AppPermission({
    required this.id,
    required this.name,
    required this.description,
    required this.module,
  });

  factory AppPermission.fromMap(String id, Map<String, dynamic> map) {
    return AppPermission(
      id: id,
      name: readString(map, 'name'),
      description: readString(map, 'description'),
      module: readString(map, 'module'),
    );
  }

  final String id;
  final String name;
  final String description;
  final String module;

  Map<String, dynamic> toMap() {
    return {'name': name, 'description': description, 'module': module};
  }
}