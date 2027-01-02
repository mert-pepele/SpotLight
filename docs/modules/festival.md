# FEST — Festival, Dönem ve Kategori

- Prompt: [PDD-009](../prompts/009-festival-edition-category.md)
- Gereksinimler: FR-FEST-01 – 06 · İş kuralları: BR-03, BR-14 · Bütünlük: DI-07

## Amaç

Festivallerin, festivale bağlı yıllık dönemlerin ve dönem kategorilerinin yönetimi; dönemin
durumunun yaşam döngüsü boyunca ileri taşınması.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S08 Festival Dönemleri | `lib/screens/festival/edition_list_screen.dart`, `festival_manager_sheet.dart`, `lib/widgets/festival_dialogs.dart` | Tüm roller (festival: `festival.manage`) |
| S09 Dönem Detayı | `lib/screens/festival/edition_detail_screen.dart` | Tüm roller |
| S10 Dönem Formu (kategoriler dahil) | `lib/screens/festival/edition_form_screen.dart` | `edition.manage` |

## Veri

- `festivals`, `editions` (`status`, başvuru ve festival tarihleri), `categories` (`maxDurationMinutes`)
- `audit_logs`: `edition_status_changed`

## Durumlar

`draft → open → screening → judging → completed` (yalnızca ileri, `EditionStatus.next`).
`completed` olunca sonuçlar yayınlanır ve katılımcılara bildirim gider (`AwardService.notifyResults`).

## Kod

- `FestivalService`: `getFestivals`, `saveFestival`, `getEditions`, `getEdition`, `saveEdition`,
  `advanceStatus`, `deleteEdition`, `getCategories`, `saveCategory`, `deleteCategory`, `validateDates`
- `Edition.acceptsSubmissionsAt()` (BR-03)

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Festival oluşturma / güncelleme | `festival.manage` | `festivals` write: `can('festival.manage')` |
| Taslak dönemleri görme (BR-14) | Yöneticiler dışında sorgu `status != draft` | `editions` read: `status != 'draft' \|\| can('edition.manage')` |
| Dönem / kategori yönetimi | `edition.manage` | `editions`, `categories` write: `can('edition.manage')`; dönem yalnızca taslakken silinir |
| Başvurusu olan dönem / kategori silme (DI-07) | Servis önce `submissions` sorgular | — |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- Form: festival adı, şehir, açıklama, dönem başlığı zorunlu; yıl ve kategori süresi sayı aralığı kontrolünden geçer; logo bağlantısı `http(s)` olmalı.
- Tarih kuralları: "Başvuru başlangıcı bitişten önce olmalıdır.", "Başvurular festival başlamadan kapanmalıdır.", "Festival bitişi başlangıçtan önce olamaz."
- Silme: "Yalnızca taslak dönemler silinebilir.", "Başvurusu olan dönem silinemez.", "Başvurusu olan kategori silinemez." (DI-07)
- Durum: yalnızca ileri; son durumda "Dönem zaten tamamlandı."

## Diğer modüllerle ilişkiler

- **SUB:** Başvurular yalnızca `open` dönemde ve başvuru süresi içinde yapılır.
- **SCR, JURY:** Ön eleme `screening`, puanlama `judging` aşamasında açılır.
- **AWD:** Dönem `completed` olunca sonuçlar yayınlanır ve bildirim gider; dönem detayı ödülleri gösterir.
- **PROG:** Gösterimler festival tarihleri içinde olmalıdır.
- **DISC:** Keşfet ekranı dönem ve kategori filtrelerini bu veriden üretir.
- **STAT:** Durum değişiklikleri denetim kaydına yazılır.

## Testler

- Otomatik: T-FEST-01 – 05 (`test/festival_test.dart`), durum geçişleri ve BR-03 (`test/models_test.dart`)
- Manuel: T-FEST-06 – 10
