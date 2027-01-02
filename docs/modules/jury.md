# JURY — Jüri Atama ve Puanlama

- Promptlar: [PDD-013](../prompts/013-jury-assignment.md), [PDD-014](../prompts/014-jury-scoring.md)
- Gereksinimler: FR-JURY-01 – 04 · İş kuralları: BR-08 – BR-10 · Bütünlük: DI-03, DI-04, DI-10

## Amaç

Direktörün jüri üyelerini dönem kategorilerine ataması; jürinin atandığı kategorideki seçki
filmlerini 5 kriterde 1–10 arası puanlaması.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S18 Jüri Atama | `lib/screens/jury/jury_assignment_screen.dart` | `jury.assign` (Direktör, Admin) |
| S19 Jüri Değerlendirme Listesi | `lib/screens/jury/jury_evaluation_screen.dart` | Jüri (`score.submit`) |
| S20 Puanlama Formu | `lib/screens/jury/score_form_screen.dart`, `lib/widgets/score_slider.dart` | Jüri |

## Veri

- `jury_assignments` — kimlik `{editionId}_{categoryId}_{juryId}` (DI-04)
- `scores` — kimlik `{submissionId}_{juryId}` (DI-03), 5 kriter 1–10 (DI-10), yorum
- `notifications` (jüriye atama bildirimi)

## Kod

- `JuryService`: `getJuryMembers`, `getAssignments`, `assign`, `removeAssignment`, `canManageAssignments`, `availableJury`
- `ScoreService`: `getMyAssignments`, `getShortlisted`, `getMyScores`, `saveScore`, `validateScore`
- `Score.average` — beş kriterin ortalaması

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Atama | Menü: `jury.assign`; tamamlanmış dönemde kilitli | `jury_assignments` create: `can('jury.assign')`, kimlik biçimi, hedef kullanıcı `jury` rolünde |
| Puan verme / güncelleme (BR-08, BR-09) | Yalnızca atanan kategori, `judging` aşaması | `scores` create/update: `can('score.submit')`, kendi puanı, atama var, başvuru `shortlisted`, dönem `judging`, puanlar 1–10 |
| Puanları görme (BR-10) | Jüri yalnızca kendi puanını görür | `scores` read: `score.view_all`, `stats.view` veya puanı veren jüri |

## Testler

- Otomatik: T-JURY-01 – 03 (`jury_test.dart`), T-SCORE-01 – 04 (`score_test.dart`), DI-03 ve ortalama (`models_test.dart`), puan aralığı (`validators_test.dart`)
- Manuel: T-JURY-04 – 08, T-SCORE-05 – 08
- Security Rules: T-AUTHZ-08
