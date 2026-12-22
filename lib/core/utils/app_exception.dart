/// Kullanıcıya gösterilecek Türkçe hata mesajı taşıyan istisna.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}