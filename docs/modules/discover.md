# DISC — Keşfet ve Favoriler

- Prompt: [PDD-017](../prompts/017-discover-and-favorites.md)
- Gereksinimler: FR-DISC-01, FR-DISC-02 · Bütünlük: DI-05

## Amaç

Seçki filmlerinin ada ve yapımcıya göre aranması; dönem, kategori ve türe göre filtrelenmesi;
filmlerin favorilere eklenmesi.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S24 Keşfet | `lib/screens/discover/discover_screen.dart` | Tüm roller |
| S25 Favorilerim | `lib/screens/discover/favorites_screen.dart` | Tüm roller |
| S13 Film Detayı → favori butonu | `lib/screens/discover/favorite_button.dart` | Tüm roller |

## Veri

- `submissions` (`shortlisted`), `films` (`isPublic`), `favorites` — kimlik `{userId}_{filmId}` (DI-05)

## Kod

- `DiscoverService`: `getCatalog`, `buildCatalog`, `normalize` (Türkçe büyük/küçük harf), `filterCatalog`
- `FavoriteService`: `getMyFavorites`, `isFavorite`, `add`, `remove`

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Seçkiyi görme | Yalnızca seçki filmleri listelenir | `submissions` read: `status == 'shortlisted'`; `films` read: `isPublic` |
| Favoriler | Yalnızca kendi favorileri | `favorites`: yalnızca sahibi okur / ekler / siler, kimlik biçimi zorunlu |

## Testler

- Otomatik: T-DISC-01 – 06 (`test/discover_test.dart`)
- Manuel: T-DISC-07 – 10
