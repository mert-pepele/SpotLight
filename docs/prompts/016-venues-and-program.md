# PDD-016 — Mekanlar ve Gösterim Programı

## 1. Prompt kimliği

- Prompt ID: PDD-016
- Prompt sürümü: 1.0.0
- Modül: PROG
- Ekranlar: S22 Mekan Yönetimi, S23 Gösterim Programı
- Önceki adımlar: PDD-012 (seçki), PDD-015 (sonuçlar)

## 2. Amaç ve kapsam

Direktör ve Admin'in gösterim salonlarını yönetmesini ve seçki filmleri için gösterim
programı hazırlamasını; tüm kullanıcıların programı gün ve salona göre filtreleyerek
görmesini sağla.

## 3. Veri

- `venues` (CRUD), `screenings` (CRUD)
- Okuma: `editions`, `submissions` (seçki), `films` (süre ve başlık)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S22 | Salonlar (ad, adres, kapasite); ekleme, düzenleme, onaylı silme; yükleniyor / hata / boş durumları. |
| S23 | Dönem seçimi; gün ve salon filtre çipleri; günlere göre gruplanmış liste (başlangıç–bitiş saati, film, salon, süre). Gösterime dokununca film detayı açılır. `schedule.manage` için gösterim ekleme, düzenleme, silme. Film seçimi yalnızca seçki filmlerinden yapılır; süre filmden alınır; tarih seçici festival günleriyle sınırlıdır. |

## 5. İş kuralları

- BR-12: Programa yalnızca seçki filmleri eklenir; aynı salonda zamanı kesişen iki gösterim
  olamaz (`Screening.overlapsWith`); düzenlenen gösterim kendisiyle karşılaştırılmaz.
- Gösterim başlangıcı festival başlangıç günü ile festival bitişi arasında olmalıdır.
- DI-08: Gösterimi olan mekan silinemez.

## 6. Backend ve güvenlik

- `venues` yazma: `venue.manage`; `screenings` yazma: `schedule.manage` (Admin, Direktör).
- Okuma: tüm aktif kullanıcılar.
- Çakışma kontrolü servis katmanında yapılır; Security Rules sorgu çalıştıramadığı için
  bu kural backend'de rol kontrolüyle sınırlıdır (yalnızca yetkili roller program yazabilir).

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-PROG-01–05 | Gösterim planlama kuralları | Birim testi |✅|
| T-PROG-06 | Saat biçimi | Birim testi |✅|
| T-PROG-07 | Direktör iki salon ekler | Manuel |✅|
| T-PROG-08 | Son Kare için gösterim eklenir | Manuel |✅|
| T-PROG-09 | Aynı salonda çakışan gösterim reddedilir | Manuel |✅|
| T-PROG-10 | Gösterimi olan salon silinemez | Manuel |✅|
| T-PROG-11 | İzleyici programı görür, filtreler, film detayına geçer | Manuel |✅|
| T-PROG-12 | İzleyici gösterim ekleme butonunu görmez | Manuel |✅|

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 72 test geçti
- Commit: `PDD-016 - Mekanlar ve gösterim programı`