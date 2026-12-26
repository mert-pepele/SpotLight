# PDD-010 — Filmler ve Ekip Üyeleri

## 1. Prompt kimliği

- Prompt ID: PDD-010
- Prompt sürümü: 1.0.0
- Modül: FILM
- Ekranlar: S11 Filmlerim, S12 Film Formu, S13 Film Detayı
- Önceki adımlar: PDD-007 (yetkiler), PDD-009 (ortak bileşenler)

## 2. Amaç ve kapsam

Yapımcının filmlerini ve ekip bilgilerini oluşturmasını, listelemesini, güncellemesini ve
silmesini sağla. Film detayını sahibi ve yetkili roller için göster.
S13'teki başvuru butonu PDD-011'in, favori butonu PDD-017'nin kapsamındadır.

## 3. Veri

- `films`, `crew_members` (bkz. `04-database-design.md` §2.7–2.8)
- `submissions`: silme öncesi bütünlük kontrolü (DI-06)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S11 | Yapımcının filmleri: poster, ad, tür, süre, yıl; seçkideyse "Seçkide" etiketi. "Yeni film" butonu. Yükleniyor / hata / boş durumları. |
| S12 | Ad, özet, süre (1–60 dk), yapım yılı, dil, tür, video bağlantısı (zorunlu), poster bağlantısı (isteğe bağlı). Yeni film kaydedildikten sonra ekip bölümü açılır; ekip üyesi ekleme, düzenleme, silme. |
| S13 | Poster, bilgiler, özet, ekip. Video bağlantısı yalnızca sahibine, ön eleme ve jüriye gösterilir ve kopyalanabilir. Sahibine düzenleme ve onaylı silme. |

## 5. İş kuralları

- BR-06: Yapımcı yalnızca kendi filmlerini görür ve yönetir.
- BR-15: Video dosyası yüklenmez; yalnızca bağlantı tutulur.
- DI-06: Başvurusu olan film silinemez.
- DI-09: Film silinince ekip üyeleri toplu olarak (batch) silinir. Favoriler yalnızca
  seçkideki filmlere eklenebildiğinden ve seçkideki filmin başvurusu olduğundan,
  silinebilen bir filmin favorisi olamaz.
- Yeni film `isPublic: false` ile oluşturulur; bu alanı yalnızca ön eleme değiştirir.

## 6. Backend ve güvenlik

- `films` oluşturma: `film.own`, `ownerId == uid`, `isPublic == false`.
- `films` güncelleme: sahibi, `isPublic` alanını değiştiremez.
- `crew_members` yazma: yalnızca filmin sahibi (film dokümanından doğrulanır).
- Bilinen sınır: Firestore alan bazında okuma kısıtı desteklemez; seçkideki filmlerin
  `videoUrl` alanı teknik olarak aktif kullanıcılara okunurdur. Arayüz bu alanı yalnızca
  yetkili rollere gösterir.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-FILM-01 | Boş formda zorunlu alan hataları görünür | Widget testi | |
| T-FILM-02 | Geçersiz video bağlantısı reddedilir | Widget testi | |
| T-FILM-03 | Poster yoksa yer tutucu gösterilir | Widget testi | |
| T-FILM-04 | Yapımcı film ekler, Filmlerim'de görünür | Manuel | |
| T-FILM-05 | Filme iki ekip üyesi eklenir, detayda görünür | Manuel | |
| T-FILM-06 | Film düzenlenir | Manuel | |
| T-FILM-07 | Başvurusu olmayan film silinir | Manuel | |
| T-FILM-08 | İzleyici menüsünde Filmlerim görünmez | Manuel | |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-010 - Filmler ve ekip üyeleri`