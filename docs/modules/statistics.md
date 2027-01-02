# STAT — İstatistik ve Denetim Kaydı

- Promptlar: [PDD-012](../prompts/012-screening.md), [PDD-019](../prompts/019-roles-and-statistics.md)
- Gereksinimler: FR-STAT-01, FR-STAT-02

## Amaç

Admin ve Direktör için dönem bazında başvuru, jüri puanlama ilerlemesi ve kullanıcı
istatistikleri; kritik işlemlerin değiştirilemez denetim kaydı.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S28 İstatistikler | `lib/screens/stats/statistics_screen.dart` | `stats.view` (denetim bölümü: `audit.view`) |

## Veri

- Okuma: `submissions`, `jury_assignments`, `scores`, `users`, `audit_logs`
- Yazma: `audit_logs` — `role_changed`, `user_deactivated`, `screening_decided`,
  `edition_status_changed`, `award_decided`, `role_permissions_changed`, `roles_reset`

## Kod

- `StatsService`: `getEditionData`, `getUsers`, `getRecentAuditLogs`, `countByStatus`,
  `countByCategory`, `juryProgress`, `countByRole`, `auditActionLabel`
- `AuditService.log` — `FestivalService`, `ScreeningService`, `AwardService`, `UserService`, `RoleService` tarafından çağrılır

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| İstatistikleri görme | Menü: `stats.view` | `submissions`, `jury_assignments`, `scores`, `users` read: `can('stats.view')` |
| Denetim kayıtlarını görme | Bölüm: `audit.view` | `audit_logs` read: `can('audit.view')` |
| Denetim kaydı yazma | Servisler | create: aktif kullanıcı, `actorId == uid`; update/delete: `false` |

## Testler

- Otomatik: T-STAT-01 – 03 (`test/role_stats_test.dart`)
- Manuel: T-STAT-04, T-STAT-05, T-FEST-09, T-SCR-11
- Security Rules: T-AUTHZ-12
