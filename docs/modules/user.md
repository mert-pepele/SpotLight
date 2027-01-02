# USER — Profil, Ayarlar ve Kullanıcı Yönetimi

- Promptlar: [PDD-008](../prompts/008-home-profile-settings.md), [PDD-018](../prompts/018-notifications-and-users.md)
- Gereksinimler: FR-USER-01 – 05 · İş kuralları: BR-02, BR-13

## Amaç

Kullanıcının profilini ve tercihlerini (bildirim, koyu tema) yönetmesi; Admin'in kullanıcıları
listelemesi, araması, rollerini değiştirmesi ve hesapları aktif/pasif yapması.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S05 Profil | `lib/screens/profile/profile_screen.dart` | Tüm roller |
| S06 Ayarlar | `lib/screens/profile/settings_screen.dart` | Tüm roller |
| S26 Kullanıcı Yönetimi | `lib/screens/admin/user_management_screen.dart`, `lib/widgets/user_dialogs.dart` | Admin (`user.manage`) |

## Veri

- `users` (profil alanları, `role`, `isActive`, `notificationsEnabled`, `darkMode`)
- `audit_logs` (`role_changed`, `user_deactivated`), `notifications` (rol değişikliği)

## Kod

- `UserService`: `updateProfile`, `updateSettings`, `getAllUsers`, `changeRole`, `setActive`,
  `validateRoleChange`, `filterUsers` (Türkçe uyumlu arama)
- `lib/core/theme/app_theme.dart`: koyu tema tercihi

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Profil / ayar güncelleme | Yalnızca kendi profili | `users` update: sahibi, yalnızca profil alanları (`changedOnly`) |
| Kullanıcı listesi | Menü: `user.manage` | `users` read: sahibi veya `user.manage`, `jury.assign`, `stats.view` |
| Rol / aktiflik değiştirme | Kendi kaydı kilitli (BR-13) | `users` update: `isAdmin() && !isOwner`, yalnızca `role`, `isActive`, `updatedAt` |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- Profil: ad soyad zorunlu.
- Rol değişikliği: "Kendi rolünü değiştiremezsin.", "Geçersiz rol.", "Kullanıcı zaten bu rolde." (BR-13)
- Aktiflik: "Kendi hesabını pasif yapamazsın." (BR-13)
- Admin kendi kaydına dokunduğunda düzenleme diyaloğu açılmaz, bilgi mesajı gösterilir.

## Diğer modüllerle ilişkiler

- **AUTH:** Pasif yapılan kullanıcı girişte engellenir.
- **ROLE:** Rol seçenekleri `AppRoles`; yeni rol bir sonraki girişte menüye yansır.
- **NOTIF:** Rol değişikliğinde kullanıcıya bildirim gönderilir.
- **STAT:** Rol değişikliği ve pasifleştirme denetim kaydına yazılır; kullanıcı sayıları istatistiklerde kullanılır.
- **JURY:** Jüri atama ekranı `jury` rolündeki aktif kullanıcıları listeler.

## Testler

- Otomatik: T-USER-01 – 05 (`test/user_test.dart`)
- Manuel: T-HOME-06, T-HOME-07, T-USER-06 – 09
- Security Rules: T-AUTHZ-02, T-AUTHZ-11
