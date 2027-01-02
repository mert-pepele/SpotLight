# AUTH — Kimlik Doğrulama

- Prompt: [PDD-006](../prompts/006-authentication.md)
- Gereksinimler: FR-AUTH-01 – 06 · İş kuralları: BR-01, BR-02 · NFR-07

## Amaç

Kullanıcının e-posta ve şifreyle kayıt olması, giriş ve çıkış yapması, oturumun korunması,
şifre sıfırlama ve pasif hesapların engellenmesi.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S01 Açılış | `lib/screens/auth/splash_screen.dart` | Herkes |
| S02 Giriş (şifre sıfırlama diyaloğu) | `lib/screens/auth/login_screen.dart`, `lib/widgets/auth_dialogs.dart` | Herkes |
| S03 Kayıt | `lib/screens/auth/register_screen.dart` | Herkes |

## Veri

- Firebase Authentication (e-posta / şifre). Şifreler uygulamada saklanmaz.
- `users`: kayıtta `{uid}` kimliğiyle oluşturulur (`role`, `isActive`, `email`, `fullName` ...).

## Kod

- `AuthService`: `register`, `signIn`, `signOut`, `restoreSession`, `sendPasswordReset`
- `SessionService`: giriş yapan kullanıcıyı ve rolünü yükler (`load`), `can()`, `hasRole()`, `clear()`
- `lib/core/utils/validators.dart`: e-posta, şifre (en az 6 karakter), zorunlu alan

## Akış

1. Kayıt: Auth hesabı açılır → `users/{uid}` dokümanı `isActive: true` ve seçilen rolle yazılır.
2. Giriş: `users` ve `roles/{rol}` okunur → `SessionService` doldurulur → ana sayfa.
3. Pasif hesap (FR-AUTH-06): uyarı gösterilir, oturum kapatılır.
4. Açılış (S01): mevcut oturum varsa ana sayfaya, yoksa girişe yönlendirilir.

## Yetkilendirme

| Kural | Arayüz | Backend (`firestore.rules`) |
|---|---|---|
| BR-01 Kayıtta yalnızca İzleyici / Yapımcı | Kayıt formunda yalnızca `AppRoles.selfRegister` | `users` create: `role in ['viewer','filmmaker']`, `isActive == true`, e-posta token ile aynı |
| BR-02 Pasif kullanıcı erişemez | Girişte uyarı ve çıkış | Tüm yetki fonksiyonları `isActive()` içerir |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- Form: e-posta biçimi, şifre en az 6 karakter, ad soyad zorunlu, kayıtta şifre tekrarı eşleşmeli (`validators.dart`).
- Kayıtta yalnızca İzleyici / Yapımcı: aksi hâlde "Bu rol kayıt sırasında seçilemez."
- Firebase hata kodları Türkçeye çevrilir: "E-posta veya şifre hatalı.", "Bu e-posta ile zaten bir hesap var.",
  "Şifre çok zayıf.", "Çok fazla deneme yapıldı.", "İnternet bağlantısı yok."
- Pasif hesap: "Hesabınız pasif durumda. Yöneticiyle iletişime geçin." ve oturum kapatılır (BR-02).

## Diğer modüllerle ilişkiler

- **USER:** Kayıt `users` dokümanını oluşturur; profil ve ayarlar bu dokümanı kullanır.
- **ROLE:** Giriş sonrası `SessionService` kullanıcının rol dokümanını yükler; menü ve butonlar `can()` ile bu veriye bağlıdır.
- **Tüm modüller:** Oturum açmamış kullanıcı açılış ekranından giriş ekranına yönlendirilir; Security Rules `isActive()` ile her isteği denetler.

## Testler

- Otomatik: T-AUTH-01 – 04 (`test/widget_test.dart`), BR-01 (`test/seed_data_test.dart`), doğrulamalar (`test/validators_test.dart`)
- Manuel: T-AUTH-05 – 09
- Security Rules: T-AUTHZ-03
