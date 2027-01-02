# SUB — Başvuru

- Prompt: [PDD-011](../prompts/011-submissions.md)
- Gereksinimler: FR-SUB-01 – 06 · İş kuralları: BR-03 – BR-06 · Bütünlük: DI-01

## Amaç

Yapımcının filmiyle bir dönemin kategorisine taslak başvuru oluşturması, göndermesi,
gerekirse geri çekmesi ve sürecini takip etmesi.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S13 Film Detayı → "Başvur" | `lib/screens/submission/submission_create_sheet.dart` | Yapımcı |
| S14 Başvurularım | `lib/screens/submission/submission_list_screen.dart` | Yapımcı (`submission.own`) |
| S15 Başvuru Detayı | `lib/screens/submission/submission_detail_screen.dart` | Sahibi, `submission.review` |

## Veri

- `submissions` — kimlik `{filmId}_{editionId}` (DI-01, BR-04); `screening_reviews` (karar notu, okuma)

## Durumlar

`draft → submitted → shortlisted / rejected`; `submitted → withdrawn` (ön eleme başlamadan).

## Kod

- `SubmissionService`: `getMySubmissions`, `getFilmSubmissions`, `getSubmission`, `getScreeningReview`,
  `createDraft`, `changeCategory`, `submit`, `withdraw`, `deleteDraft`,
  `validateCategoryFit`, `validateSubmit`, `canWithdraw`

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Taslak oluşturma (BR-03, BR-04) | Yalnızca açık dönemler | create: `can('submission.own')`, sahibi, `draft`, kimlik biçimi, filmin sahibi, dönem `open` |
| Düzenleme / gönderme (BR-03, BR-05) | Yalnızca taslakta butonlar | update: sahibi, taslak; gönderme dönem açıkken ve bitiş tarihinden önce |
| Geri çekme (FR-SUB-04) | `canWithdraw` | update: `submitted → withdrawn`, dönem `open` |
| Silme (BR-05) | Yalnızca taslak | delete: sahibi, `draft` |
| Okuma (BR-06) | Sorgular `ownerId == uid` | read: sahibi, `submission.review`, `stats.view` veya `shortlisted` |

## Testler

- Otomatik: T-SUB-01 – 10 (`test/submission_test.dart`), DI-01 (`models_test.dart`)
- Manuel: T-SUB-11 – 15
- Security Rules: T-AUTHZ-05
