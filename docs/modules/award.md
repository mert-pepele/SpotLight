# AWD — Ödüller ve Sonuçlar

- Prompt: [PDD-015](../prompts/015-awards-and-results.md)
- Gereksinimler: FR-AWD-01 – 03 · İş kuralları: BR-11

## Amaç

Direktörün dönem için ödül tanımlaması, jüri puan ortalamalarına göre sıralamayı görüp
kazananları seçmesi ve dönemi tamamlayarak sonuçları yayınlaması.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S21 Ödül Yönetimi | `lib/screens/award/award_management_screen.dart`, `lib/widgets/award_dialogs.dart` | `award.manage` (Direktör, Admin) |
| S09 Dönem Detayı → ödüller | `lib/screens/festival/edition_detail_screen.dart` | Tüm roller (dönem tamamlanınca) |

## Veri

- `awards` (`editionId`, isteğe bağlı `categoryId`, kazanan başvuru)
- `scores`, `submissions` (sıralama için), `notifications` (sonuç ve ödül), `audit_logs` (`award_decided`)

## Kod

- `AwardService`: `getAwards`, `saveAward`, `deleteAward`, `getRanking`, `buildRanking`,
  `setWinner`, `validateWinner`, `canEditAwards`, `notifyResults`

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Ödül tanımlama / kazanan seçme (BR-11) | Menü: `award.manage`; yalnızca seçki başvuruları; tamamlanmış dönemde kilitli | `awards` write: `can('award.manage')`; BR-11 servis katmanında (`validateWinner`) |
| Sonuçları görme (FR-AWD-03) | Kazananlar yalnızca `completed` dönemde gösterilir | `awards` read: aktif kullanıcı |

## Testler

- Otomatik: T-AWD-01 – 06 (`test/award_test.dart`)
- Manuel: T-AWD-07 – 11
