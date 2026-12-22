# PDD-006 — Kimlik Doğrulama: Kayıt, Giriş ve Oturum

## 1. Prompt kimliği

- Prompt ID: PDD-006
- Prompt sürümü: 1.0.0
- Modül: AUTH
- Ekranlar: S01 Açılış, S02 Giriş, S03 Kayıt
- Önceki adımlar: PDD-004 (Firebase), PDD-005 (modeller)

## 2. Amaç ve kapsam

Kullanıcıların e-posta ve şifre ile kayıt olmasını, giriş/çıkış yapmasını, şifre
sıfırlamasını ve uygulama yeniden açıldığında oturumun korunmasını sağla.
Rol bazlı ana sayfa bu promptun kapsamı dışındadır (PDD-008); giriş sonrası geçici bir
ana sayfa gösterilir.

## 3. Veri

- Firebase Authentication: e-posta / şifre hesapları.
- `users/{uid}`: kayıt sırasında `fullName`, `email`, `role`, `isActive: true`,
  `notificationsEnabled: true`, `darkMode: false`, `createdAt`, `updatedAt` yazılır.
- `roles/{rol}`: giriş sonrası yetki listesi okunur (`SessionService`).
- E-posta adresleri küçük harfe çevrilerek saklanır.

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S01 Açılış | Oturum varsa kullanıcı kaydını yükler ve ana sayfaya, yoksa girişe yönlendirir. Pasif kullanıcıyı uyarı mesajıyla girişe yönlendirir. Ağ hatasında "Tekrar dene" gösterir. |
| S02 Giriş | E-posta ve şifre doğrulanır; işlem sırasında buton yükleniyor göstergesine döner; hata mesajı formun üstünde gösterilir. "Şifremi unuttum" diyaloğu sıfırlama e-postası gönderir. |
| S03 Kayıt | Ad soyad, e-posta, şifre, şifre tekrarı ve hesap türü (İzleyici / Yapımcı) alınır. Başarılı kayıtta ana sayfaya geçilir. |
| Geçici ana sayfa | Kullanıcı adı ve rolü gösterilir, çıkış yapılabilir. |

## 5. İş kuralları

- BR-01: Kayıtta yalnızca `viewer` ve `filmmaker` seçilebilir. Arayüzde yalnızca bu iki
  seçenek gösterilir; `AuthService` başka rolü reddeder; Security Rules sunucuda reddeder.
- BR-02: `isActive == false` olan kullanıcının oturumu kapatılır ve uyarı gösterilir.
  Kullanıcının bu kontrol için kendi kaydını okumasına izin verilir.

## 6. Backend ve güvenlik

- `firestore.rules`:
  - `users/{userId}` okunması yalnızca sahibine açıktır.
  - Oluşturma yalnızca sahibi tarafından, rol `viewer`/`filmmaker`, `isActive == true`
    ve e-posta oturumdaki e-postayla aynıysa yapılabilir.
  - Güncelleme ve silme PDD-007'ye kadar kapalıdır.
- `SessionService` yetkileri yalnızca arayüz için tutar.

## 7. Hata yönetimi

| Firebase kodu | Kullanıcıya gösterilen mesaj |
|---|---|
| invalid-credential, wrong-password, user-not-found | E-posta veya şifre hatalı. |
| email-already-in-use | Bu e-posta ile zaten bir hesap var. |
| weak-password | Şifre çok zayıf. En az 6 karakter kullanın. |
| invalid-email | E-posta adresi geçersiz. |
| too-many-requests | Çok fazla deneme yapıldı. Biraz sonra tekrar deneyin. |
| network-request-failed | İnternet bağlantısı yok. |

Form doğrulamaları `Validators` sınıfından gelir.

## 8. Dosyalar

- `lib/services/auth_service.dart`, `lib/services/session_service.dart`
- `lib/screens/auth/splash_screen.dart`, `login_screen.dart`, `register_screen.dart`
- `lib/screens/home/home_screen.dart` (geçici)
- `lib/widgets/auth_dialogs.dart`, `lib/core/utils/app_exception.dart`
- Kaldırılan: `firebase_check_screen.dart`, `health_service.dart` (PDD-004 geçici dosyaları)

## 9. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-AUTH-01 | Boş giriş formunda hata mesajları görünür | Widget testi | |
| T-AUTH-02 | Girişten kayıt ekranına geçilir | Widget testi | |
| T-AUTH-03 | Kayıtta şifreler eşleşmezse hata verir | Widget testi | |
| T-AUTH-04 | Kayıtta yalnızca İzleyici ve Yapımcı seçilebilir | Widget testi | |
| T-AUTH-05 | Yeni kullanıcı kaydolur, Firestore'da `users` kaydı oluşur | Manuel (emülatör) | |
| T-AUTH-06 | Yanlış şifreyle girişte "E-posta veya şifre hatalı." görünür | Manuel | |
| T-AUTH-07 | Çıkış yapılır, tekrar giriş yapılır | Manuel | |
| T-AUTH-08 | Uygulama kapatılıp açılınca oturum korunur | Manuel | |
| T-AUTH-09 | Şifre sıfırlama e-postası gelir | Manuel | |

## 10. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-006 - Kayıt, giriş, açılış ekranları ve oturum yönetimi`