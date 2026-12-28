# PDD-012 — Ön Eleme, Bildirim ve Denetim Kaydı

## 1. Prompt kimliği

- Prompt ID: PDD-012
- Prompt sürümü: 1.0.0
- Modül: SCR, NOTIF
- Ekranlar: S16 Ön Eleme Kuyruğu, S17 Ön Eleme Değerlendirme
- Önceki adımlar: PDD-009 (dönem durumları), PDD-011 (başvurular)

## 2. Amaç ve kapsam

Ön eleme görevlisinin, "Ön elemede" durumundaki dönemlerin gönderilmiş başvurularını
inceleyip seçkiye almasını veya reddetmesini sağla. Kararı denetim kaydına yaz ve yapımcıya
uygulama içi bildirim gönder. Direktör ve Admin kuyruğu görüntüler, karar veremez.

## 3. Veri

- Okuma: `editions`, `submissions`, `films`, `crew_members`, `screening_reviews`
- Yazma (tek batch): `screening_reviews/{submissionId}` oluşturma, `submissions` durum
  güncelleme, seçkiye kalırsa `films.isPublic = true`
- Yazma (batch sonrası): `audit_logs` (`screening_decided`), `notifications` (yapımcıya)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S16 | Ön elemede / jüride / tamamlanmış dönemler seçilebilir (varsayılan: ön elemedeki). "Bekleyen" ve "Karar verilen" sekmeleri sayılarla gösterilir. Kategori filtre çipleri. Başvuruya dokununca S17 açılır. |
| S17 | Poster, film bilgileri, kategori, özet, video bağlantısı (kopyalanabilir), ekip. Yetkili ve dönem uygunsa karar paneli: Seçkiye al / Reddet, not (reddetmede zorunlu), onay diyaloğu. Aksi hâlde mevcut karar veya neden karar verilemediği gösterilir. |

## 5. İş kuralları

- BR-07: Yalnızca `submitted` başvurulara karar verilir; reddetmede not zorunludur.
- Karar yalnızca dönem `screening` durumundayken verilir.
- DI-02: Bir başvurunun tek kararı olur; karar değiştirilemez.
- Seçkiye kalan filmin `isPublic` alanı `true` yapılır (Keşfet ve programda görünür olur).
- Kararın sonucu yapımcıya bildirim olarak gönderilir (FR-NOTIF-02).

## 6. Backend ve güvenlik

- `screening_reviews` oluşturma: `screening.decide`, `screenerId == uid`, reddetmede not dolu.
- `submissions` karar güncellemesi: `screening.decide`, durum `submitted` → `shortlisted`/`rejected`,
  yalnızca `status`, `decidedAt`, `updatedAt` değişir, dönem `screening`.
- `films`: `screening.decide` yalnızca `isPublic` ve `updatedAt` alanlarını değiştirebilir.
- `notifications`: başka kullanıcıya oluşturma `notification.send` gerektirir.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-SCR-01–06 | Karar doğrulama kuralları | Birim testi | |
| T-SCR-07 | Ön eleme görevlisi kuyrukta 2 bekleyen başvuru görür | Manuel | |
| T-SCR-08 | Başvuru seçkiye alınır; film "Seçkide" olur | Manuel | |
| T-SCR-09 | Notsuz reddetme engellenir, notlu reddetme kaydedilir | Manuel | |
| T-SCR-10 | Yapımcı başvuru detayında kararı ve notu görür | Manuel | |
| T-SCR-11 | `notifications` ve `audit_logs` kayıtları oluşur | Manuel (Console) | |
| T-SCR-12 | Admin kuyruğu görür, karar paneli görmez | Manuel | |
| T-SCR-13 | Ön eleme başladıktan sonra yapımcı geri çekme butonunu görmez | Manuel | |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-012 - Ön eleme, bildirim ve denetim kaydı`