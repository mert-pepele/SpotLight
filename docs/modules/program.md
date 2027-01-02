# PROG — Mekan ve Gösterim Programı

- Prompt: [PDD-016](../prompts/016-venues-and-program.md)
- Gereksinimler: FR-PROG-01 – 03 · İş kuralları: BR-12 · Bütünlük: DI-08

## Amaç

Gösterim mekanlarının yönetimi; seçki filmleri için gösterim planlanması ve programın tüm
kullanıcılara gün ve mekana göre sunulması.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S22 Mekan Yönetimi | `lib/screens/program/venue_management_screen.dart` | `venue.manage` |
| S23 Gösterim Programı | `lib/screens/program/program_screen.dart`, `lib/widgets/program_dialogs.dart` | Tüm roller (düzenleme: `schedule.manage`) |

## Veri

- `venues` (ad, adres, kapasite), `screenings` (film, mekan, başlangıç, süre)

## Kod

- `ProgramService`: `getVenues`, `saveVenue`, `deleteVenue`, `getScreenings`, `getShortlisted`,
  `saveScreening`, `deleteScreening`, `validateScreening`
- `Screening.overlapsWith` — aynı mekanda zaman çakışması (BR-12)
- Gösterimi olan mekan silinemez (DI-08)

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Mekan yönetimi | Menü: `venue.manage` | `venues` write: `can('venue.manage')` |
| Gösterim ekleme (BR-12) | Buton: `schedule.manage`; yalnızca seçki filmleri, çakışma kontrolü | `screenings` write: `can('schedule.manage')`; çakışma servis katmanında |
| Programı görme | — | `venues`, `screenings` read: aktif kullanıcı |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- Mekan: salon adı ve adres zorunlu, kapasite sayı aralığı kontrolünden geçer.
- Gösterim: "Gösterim festival tarihleri içinde olmalıdır (...)"; aynı salonda çakışma varsa çakışan gösterimin salonu, saati ve filmi mesajda yazılır (BR-12).
- Silme: "Gösterimi olan mekan silinemez." (DI-08)

## Diğer modüllerle ilişkiler

- **SUB, FILM:** Gösterim eklenebilecek filmler seçkideki filmlerdir; programdan film detayına geçilir.
- **FEST:** Gösterim tarihleri dönemin festival tarihleriyle sınırlıdır.

## Testler

- Otomatik: T-PROG-01 – 06 (`test/program_test.dart`), çakışma kuralı (`models_test.dart`, 3 test)
- Manuel: T-PROG-07 – 12
- Security Rules: T-AUTHZ-10a, T-AUTHZ-10b
