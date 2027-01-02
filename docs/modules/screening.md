# SCR — Ön Eleme

- Prompt: [PDD-012](../prompts/012-screening.md)
- Gereksinimler: FR-SCR-01, FR-SCR-02 · İş kuralları: BR-07 · Bütünlük: DI-02

## Amaç

Ön Eleme Görevlisinin `screening` durumundaki dönemlerin gönderilmiş başvurularını incelemesi ve
"Seçkiye al" / "Reddet" kararı vermesi.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S16 Ön Eleme Kuyruğu | `lib/screens/screening/screening_queue_screen.dart` | `submission.review` (Ön Eleme, Direktör, Admin) |
| S17 Ön Eleme Değerlendirme | `lib/screens/screening/screening_review_screen.dart` | Karar paneli: `screening.decide` |

## Veri

- `submissions` (durum), `screening_reviews` — kimlik `submissionId` (DI-02), `films` (`isPublic`)
- `notifications` (yapımcıya karar), `audit_logs` (`screening_decided`)

## Kod

- `ScreeningService`: `getEditionSubmissions`, `decide`, `validateDecision`
- Karar: değerlendirme kaydı + başvuru durumu + (seçkide) filmin herkese açılması + bildirim + denetim kaydı

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Kuyruğu görme | Menü: `submission.review` | `submissions` read: `can('submission.review')` |
| Karar verme (BR-07) | Panel yalnızca `screening.decide`; retde not zorunlu | `submissions` update: `submitted → shortlisted/rejected`, dönem `screening`; `screening_reviews` create: retde not zorunlu |
| Kararı değiştirme | Yok | `screening_reviews` update/delete: `false` |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- "Yalnızca gönderilmiş başvurulara karar verilebilir.", "Dönem ön eleme aşamasında değil." (BR-07)
- "Reddetme kararında not zorunludur." — hem formda hem Security Rules'ta denetlenir.
- "Geçersiz karar." — yalnızca `shortlisted` / `rejected` kabul edilir.
- Verilen karar değiştirilemez; karar paneli yerine karar özeti gösterilir.

## Diğer modüllerle ilişkiler

- **SUB:** Başvuru durumunu değiştirir; yapımcı kararı ve notu başvuru detayında görür.
- **FILM:** Seçkiye alınan filmi herkese açar (`isPublic`).
- **NOTIF:** Yapımcıya karar bildirimi gönderir.
- **STAT:** Her karar denetim kaydına yazılır.
- **FEST:** Kuyruk yalnızca `screening` durumundaki dönemlerde karar almaya izin verir.

## Testler

- Otomatik: T-SCR-01 – 06 (`test/screening_test.dart`)
- Manuel: T-SCR-07 – 13
