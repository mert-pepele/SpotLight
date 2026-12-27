# PDD-011 — Başvurular

## 1. Prompt kimliği

- Prompt ID: PDD-011
- Prompt sürümü: 1.0.0
- Modül: SUB
- Ekranlar: S13 Film Detayı (başvuru butonu), S14 Başvurularım, S15 Başvuru Detayı
- Önceki adımlar: PDD-009 (dönemler), PDD-010 (filmler)

## 2. Amaç ve kapsam

Yapımcının filmi için başvuruya açık bir döneme ve kategoriye taslak başvuru oluşturmasını,
taslağı düzenlemesini, göndermesini, silmesini ve gönderilmiş başvuruyu geri çekmesini sağla.
Başvurunun süreç durumunu ve ön eleme notunu göster.

## 3. Veri

- `submissions` (kimlik `{filmId}_{editionId}`), `screening_reviews` (okuma)
- `editions`, `categories`, `films` (okuma)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S13 | Sahibine "Festivale başvur" butonu: başvuruya açık dönem ve kategori seçilir; film süresi kategori sınırını aşıyorsa uyarı gösterilir ve buton pasif olur. Sahibine filmin başvuruları listelenir. |
| S14 | Başvurular (film, dönem, kategori, tarih, durum etiketi); durum filtre çipleri; boş durum. |
| S15 | Bilgi kartı, süreç adımları (oluşturuldu, gönderildi, ön eleme / geri çekildi), ön eleme notu. Taslakta: gönder, kategori değiştir, sil. Gönderilmişse ve dönem açıksa: geri çek. Tüm işlemler onaylıdır. |

## 5. İş kuralları

- BR-03: Gönderme yalnızca dönem `open` iken ve başvuru bitişinden önce yapılır.
- BR-04: Bir film bir döneme bir kez başvurur (kimlik + önceden sorgu kontrolü).
- BR-05: Yalnızca taslak düzenlenir ve silinir.
- BR-06: Yapımcı yalnızca kendi başvurularını görür.
- FR-SUB-04: Geri çekme yalnızca dönem `open` iken yapılır; geri çekilen başvuru aynı
  döneme tekrar gönderilemez.
- Film süresi kategorinin `maxDurationMinutes` değerini aşamaz.

## 6. Backend ve güvenlik

Kurallar PDD-007'de yazıldı: taslak oluşturma (kimlik biçimi, film sahipliği, dönem açık),
taslak düzenleme/gönderme (`request.time < submissionEnd`), geri çekme (yalnızca `status`
ve `updatedAt` değişir), silme (yalnızca taslak). Kullanıcı sorguları kurala uyması için her
zaman `ownerId == uid` filtresi içerir.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-SUB-01/02 | Kategori süre sınırı kontrolü | Birim testi | |
| T-SUB-03–06 | Gönderme kuralları (taslak, süre, dönem durumu) | Birim testi | |
| T-SUB-07–09 | Geri çekme kuralları | Birim testi | |
| T-SUB-10 | Durum etiketi Türkçe | Widget testi | |
| T-SUB-11 | Taslak oluşturulur, kategori değiştirilir | Manuel | |
| T-SUB-12 | Taslak gönderilir, süreçte "Gönderildi" tarihi görünür | Manuel | |
| T-SUB-13 | Aynı film aynı döneme ikinci kez başvuramaz | Manuel | |
| T-SUB-14 | Gönderilmiş başvuru geri çekilir | Manuel | |
| T-SUB-15 | Taslak silinir | Manuel | |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-011 - Başvuru oluşturma, gönderme ve geri çekme`