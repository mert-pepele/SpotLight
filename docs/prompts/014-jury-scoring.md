# PDD-014 — Jüri Puanlama

## 1. Prompt kimliği

- Prompt ID: PDD-014
- Prompt sürümü: 1.0.0
- Modül: JURY
- Ekranlar: S19 Jüri Değerlendirme Listesi, S20 Puanlama Formu
- Önceki adımlar: PDD-012 (seçki), PDD-013 (jüri atama)

## 2. Amaç ve kapsam

Jürinin atandığı kategorilerdeki seçki filmlerini beş kriterde 1–10 arası puanlamasını,
yorum yazmasını ve puanını güncellemesini sağla. Jüri yalnızca kendi puanlarını görür.

## 3. Veri

- Okuma: `jury_assignments` (`juryId == uid`), `editions`, `submissions` (seçki), `films`,
  `scores` (`juryId == uid`)
- Yazma: `scores/{submissionId}_{juryId}`

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S19 | Her atama için kart: dönem – kategori, dönem durumu, "x / y film puanlandı" ilerleme çubuğu, filmler (puanlandıysa ortalama). Dönem jüride değilse bilgi notu. Atama yoksa boş durum. |
| S20 | Poster, film bilgileri, özet, video bağlantısı (kopyalanabilir). Hikâye, Yönetmenlik, Görüntü, Ses, Genel etki için 1–10 kaydırıcılar, canlı ortalama, yorum. Varsa önceki puan yüklenir ve "Puanı güncelle" gösterilir. Dönem jüride değilse form salt okunurdur. |

## 5. İş kuralları

- BR-08: Jüri yalnızca atandığı kategorideki seçki filmlerini puanlar.
- BR-09: Her jüri bir başvuruya tek puan kaydı oluşturur (DI-03); puan yalnızca dönem
  `judging` iken oluşturulur ve güncellenir.
- BR-10: Jüri başkalarının puanlarını göremez.
- DI-10: Kriter puanları 1–10 arasındadır; `average` beş kriterin ortalamasıdır.

## 6. Backend ve güvenlik

`scores` oluşturma ve güncelleme kuralı (PDD-007): `score.submit` yetkisi; `juryId == uid`;
kimlik `{submissionId}_{uid}`; `jury_assignments/{editionId}_{categoryId}_{uid}` mevcut;
başvuru `shortlisted`; dönem `judging`; beş kriter tam sayı ve 1–10. Okuma yalnızca puanı
verene ve `score.view_all` yetkisine açıktır. Silme kapalıdır.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-SCORE-01 | Jüri aşamasında geçerli puan kabul edilir | Birim testi | |
| T-SCORE-02 | Jüri aşaması dışında puan verilemez | Birim testi | |
| T-SCORE-03 | 1–10 dışındaki puan reddedilir | Birim testi | |
| T-SCORE-04 | Kaydırıcı etiket ve değeri gösterir | Widget testi | |
| T-SCORE-05 | Jüri, Kurmaca'daki Son Kare'yi puanlar; listede ortalama görünür | Manuel | |
| T-SCORE-06 | Puan güncellenir; Firestore'da tek doküman kalır | Manuel | |
| T-SCORE-07 | Atanmadığı kategorideki film listede görünmez | Manuel | |
| T-SCORE-08 | Direktör menüde Jüri Değerlendirme'yi görmez | Manuel | |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-014 - Jüri puanlama`