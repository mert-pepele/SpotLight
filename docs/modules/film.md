# FILM — Film ve Ekip

- Prompt: [PDD-010](../prompts/010-films-and-crew.md)
- Gereksinimler: FR-FILM-01 – 04 · İş kuralları: BR-06, BR-15 · Bütünlük: DI-06, DI-09

## Amaç

Yapımcının filmlerini ve ekip üyelerini yönetmesi; seçkiye kalan filmlerin herkese açılması.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S11 Filmlerim | `lib/screens/film/film_list_screen.dart` | Yapımcı (`film.own`) |
| S12 Film Formu (ekip dahil) | `lib/screens/film/film_form_screen.dart`, `lib/widgets/film_dialogs.dart` | Yapımcı |
| S13 Film Detayı | `lib/screens/film/film_detail_screen.dart`, `lib/widgets/poster_image.dart` | Sahibi; seçkideyse herkes |

## Veri

- `films` (`ownerId`, `isPublic`, `posterUrl`, `videoUrl`, `genre` ...), `crew_members` (`filmId`, `ownerId`)
- Video dosyası yüklenmez; yalnızca bağlantı tutulur (BR-15).

## Kod

- `FilmService`: `getMyFilms`, `getFilm`, `saveFilm`, `deleteFilm`, `getCrew`, `saveCrewMember`, `deleteCrewMember`
- Başvurusu olan film silinemez (DI-06); film silinince ekip üyeleri toplu silinir (DI-09).
  Favoriler yalnızca seçki filmlerine eklenebildiği ve bu filmlerin başvurusu olduğu için silinebilen bir filmin favorisi olmaz.

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Film oluşturma | Menü: `film.own` | `films` create: `can('film.own')`, `ownerId == uid`, `isPublic == false` |
| Film güncelleme / silme (BR-06) | Yalnızca sahibine butonlar | update/delete: sahibi, `isPublic` değiştirilemez |
| Filmi herkese açma | Ön eleme kararıyla otomatik | update: `can('screening.decide')`, yalnızca `isPublic` |
| Film okuma | — | `isPublic`, sahibi veya `submission.review`, `score.submit`, `schedule.manage` |
| Ekip üyesi | Filmin sahibi | `crew_members` create/update: filmin sahibi |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- Form: film adı ve özet zorunlu; süre ve yapım yılı sayı aralığı kontrolünden geçer; video bağlantısı zorunlu ve `http(s)` ile başlamalı (BR-15); poster bağlantısı isteğe bağlı.
- Ekip üyesi: ad soyad ve görev zorunlu.
- Silme: "Başvurusu olan film silinemez." (DI-06); bulunamayan kayıt: "Film bulunamadı."

## Diğer modüllerle ilişkiler

- **SUB:** Film detayından başvuru yapılır; başvuru film süresini kategori sınırıyla karşılaştırır.
- **SCR:** Seçkiye alınan film `isPublic` olur ve herkese açılır.
- **JURY:** Puanlama formu film bilgisini ve bağlantısını gösterir.
- **PROG:** Gösterimler seçkideki filmler için planlanır.
- **DISC:** Keşfet kataloğu ve favoriler film verisini kullanır.

## Testler

- Otomatik: T-FILM-01 – 03 (`test/film_test.dart`), film dönüşümü (`models_test.dart`), bağlantı doğrulaması (`validators_test.dart`)
- Manuel: T-FILM-04 – 08
- Security Rules: T-AUTHZ-09
