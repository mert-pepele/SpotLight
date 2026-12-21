/// Rol kodları. roles koleksiyonunun doküman kimlikleriyle aynıdır.
class AppRoles {
  AppRoles._();

  static const admin = 'admin';
  static const director = 'director';
  static const screener = 'screener';
  static const jury = 'jury';
  static const filmmaker = 'filmmaker';
  static const viewer = 'viewer';

  static const all = [admin, director, screener, jury, filmmaker, viewer];

  /// Kayıt ekranında seçilebilen roller (BR-01).
  static const selfRegister = [viewer, filmmaker];

  static String label(String code) {
    return switch (code) {
      AppRoles.admin => 'Admin',
      AppRoles.director => 'Festival Direktörü',
      AppRoles.screener => 'Ön Eleme Görevlisi',
      AppRoles.jury => 'Jüri',
      AppRoles.filmmaker => 'Yapımcı',
      AppRoles.viewer => 'İzleyici',
      _ => code,
    };
  }
}