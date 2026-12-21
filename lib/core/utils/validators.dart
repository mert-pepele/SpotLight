/// Form alanları için doğrulama kuralları. TextFormField.validator ile kullanılır.
class Validators {
  Validators._();

  static String? requiredText(String? value, {String field = 'Bu alan'}) {
    if (value == null || value.trim().isEmpty) return '$field zorunludur.';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'E-posta zorunludur.';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!pattern.hasMatch(text)) return 'Geçerli bir e-posta girin.';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Şifre zorunludur.';
    if (value.length < 6) return 'Şifre en az 6 karakter olmalıdır.';
    return null;
  }

  static String? url(String? value, {bool isRequired = false}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return isRequired ? 'Bağlantı zorunludur.' : null;
    final uri = Uri.tryParse(text);
    final isValid = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return isValid ? null : 'Geçerli bir bağlantı girin (https://...).';
  }

  static String? intInRange(
    String? value, {
    required int min,
    required int max,
    String field = 'Değer',
  }) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return '$field bir sayı olmalıdır.';
    if (number < min || number > max) {
      return '$field $min ile $max arasında olmalıdır.';
    }
    return null;
  }
}