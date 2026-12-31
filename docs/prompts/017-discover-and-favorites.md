# PDD-017 — Keşfet ve Favoriler

## 1. Prompt kimliği

- Prompt ID: PDD-017
- Prompt sürümü: 1.0.0
- Modül: DISC
- Ekranlar: S24 Keşfet, S25 Favorilerim, S13 Film Detayı (favori butonu)
- Önceki adımlar: PDD-012 (seçki), PDD-010 (film detayı)

## 2. Amaç ve kapsam

Tüm kullanıcıların seçkiye kalan filmleri ada veya yapımcıya göre aramasını; tür, dönem ve
kategoriye göre filtrelemesini; filmleri favorilere ekleyip çıkarmasını ve favorilerini
listelemesini sağla.

## 3. Veri

- Okuma: `films` (`isPublic == true`), `submissions` (`status == shortlisted`), `favorites` (kendi)
- Yazma: `favorites/{userId}_{filmId}` (oluşturma, silme)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S24 | Arama kutusu (film adı veya yapımcı; Türkçe büyük/küçük harf uyumlu), tür / dönem / kategori filtre çipleri, sonuç sayısı. Film kartı: poster, ad, tür, süre, yapımcı, dönem ve kategori etiketleri, favori butonu. Karta dokununca film detayı. Sonuç yoksa "Filtreleri temizle". |
| S25 | Favori filmler (poster, ad); dokununca film detayı; ❤️ ile çıkarma ve SnackBar bildirimi. |
| S13 | Seçkideki filmde sağ üstte favori butonu. |

## 5. İş kuralları

- FR-DISC-01: Keşfet yalnızca seçkideki (`isPublic`) filmleri listeler.
- DI-05: Favori kimliği `{userId}_{filmId}`; aynı film iki kez favorilenemez.
- Favori butonu iyimser günceller; hata olursa eski duruma döner.

## 6. Backend ve güvenlik

- **Kural değişikliği:** `submissions` okuma kuralına `status == 'shortlisted'` dalı eklendi;
  seçki listesi tüm aktif kullanıcılara açıktır (bkz. `06-authentication-authorization.md` §4).
  Diğer başvuru durumları gizli kalır.
- `favorites`: kullanıcı yalnızca kendi kayıtlarını okur, oluşturur ve siler.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-DISC-01 | Katalog film ve seçki başvurularını birleştirir | Birim testi |✅|
| T-DISC-02 | Türkçe büyük harfler doğru küçültülür | Birim testi |✅|
| T-DISC-03 | Arama film adında ve yapımcıda yapılır | Birim testi |✅|
| T-DISC-04 | Tür filtresi | Birim testi |✅|
| T-DISC-05 | Dönem ve kategori filtreleri | Birim testi |✅|
| T-DISC-06 | Eşleşme yoksa boş liste | Birim testi |✅|
| T-DISC-07 | İzleyici Keşfet'te Son Kare'yi görür, Kırık Ayna'yı görmez | Manuel |✅|
| T-DISC-08 | "SON" ve "son" aramaları aynı sonucu verir | Manuel |✅|
| T-DISC-09 | Favoriye eklenen film Favorilerim'de görünür, çıkarılabilir | Manuel |✅|
| T-DISC-10 | Film detayındaki favori butonu Keşfet ile tutarlıdır | Manuel |✅|

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 78 test geçti
- Commit: `PDD-017 - Keşfet ve favoriler`