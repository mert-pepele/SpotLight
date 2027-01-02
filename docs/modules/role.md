# ROLE — Rol ve Yetki Yönetimi

- Promptlar: [PDD-007](../prompts/007-authorization-rules.md), [PDD-008](../prompts/008-home-profile-settings.md), [PDD-019](../prompts/019-roles-and-statistics.md)
- Gereksinimler: FR-ROLE-01 – 04 · NFR-02 · Matris: [06 §2](../06-authentication-authorization.md)

## Amaç

6 rol ve 17 yetkiden oluşan yetki matrisinin merkezi olarak `roles` koleksiyonunda tutulması;
menülerin ve Security Rules'un aynı matrisi kullanması; Admin'in matrisi uygulama içinden yönetmesi.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S04 Ana Sayfa (role göre menü ve kısayollar) | `lib/screens/home/home_screen.dart`, `lib/screens/home/app_menu.dart` | Tüm roller |
| S27 Rol ve Yetki Yönetimi | `lib/screens/admin/role_management_screen.dart` | Admin (`role.manage`) |

## Veri

- `roles/{rol}`: `name`, `description`, `permissions[]`, `selfRegister`, `order`
- `permissions/{kod}`: `name`, `description`, `module`
- `audit_logs`: `role_permissions_changed`, `roles_reset`

## Kod

- Sabitler: `lib/core/constants/roles.dart`, `permissions.dart`, `seed_data.dart` (varsayılan matris)
- `SeedService.seedRolesAndPermissions()` — ilk kurulum ve "Varsayılanlara dön"
- `RoleService`: `getRoles`, `getPermissions`, `updatePermissions`, `resetToDefaults`,
  `validatePermissions`, `diffPermissions`, `orderPermissions`
- `SessionService.can()` (arayüz) ve `firestore.rules` içindeki `can()` (backend) aynı `permissions` dizisini okur
- `visibleMenuItems()` — menü elemanlarını yetkiye göre süzer

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Rolleri okuma | — | `roles` read: herkes (menü ve kurallar için) |
| Yetki değiştirme / varsayılana dönme | Menü: `role.manage`; Admin'de `user.manage`, `role.manage` kilitli | `roles`, `permissions` write: `isAdmin()` |
| Yetkiye bağlı her işlem | Menü ve butonlar `can()` ile | Kurallarda `can('yetki')` her istekte rol dokümanını okur |

Bir yetki değiştiğinde backend hemen etkilenir; menü kullanıcının bir sonraki girişinde güncellenir.

## Testler

- Otomatik: `test/seed_data_test.dart` (4), T-HOME-01 – 04 (`menu_test.dart`), T-ROLE-01 – 04
  (`role_stats_test.dart`), T-RBAC-01 – 08 (`authorization_matrix_test.dart`)
- Manuel: T-AUTHZ-01, T-HOME-05, T-ROLE-05 – 08
- Security Rules / backend: T-AUTHZ-04, T-AUTHZ-07
