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

## Testler

- Otomatik: T-USER-01 – 05 (`test/user_test.dart`)
- Manuel: T-HOME-06, T-HOME-07, T-USER-06 – 09
- Security Rules: T-AUTHZ-02, T-AUTHZ-11
