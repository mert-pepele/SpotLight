# PDD-013 — Jüri Atama

## 1. Prompt kimliği

- Prompt ID: PDD-013
- Prompt sürümü: 1.0.0
- Modül: JURY
- Ekran: S18 Jüri Atama
- Önceki adımlar: PDD-009 (kategoriler), PDD-012 (bildirim servisi)

## 2. Amaç ve kapsam

Direktör ve Admin'in jüri rolündeki kullanıcıları bir dönemin kategorilerine atamasını ve
atamayı kaldırmasını sağla. Atanan jüri üyesine uygulama içi bildirim gönder.

## 3. Veri

- Okuma: `editions`, `categories`, `users` (yalnızca `role == jury` ve aktif), `jury_assignments`, `scores`
- Yazma: `jury_assignments` (oluşturma, silme), `notifications`

## 4. Ekran davranışları

| Durum | Davranış |
|---|---|
| Dönem seçimi | Varsayılan: ön elemedeki veya jürideki dönem. |
| Kategori kartları | Her kategori için atanmış jüri çipleri ve sayısı. |
| Jüri ekle | Kategoriye henüz atanmamış aktif jüri üyeleri listelenir; seçilen atanır ve bilgilendirilir. |
| Atama kaldır | Çipteki ✕ ile, onaylı. |
| Uyarılar | Sistemde jüri yoksa bilgi kartı; tamamlanmış dönemde düzenleme kapalı. |

## 5. İş kuralları

- DI-04: Kimlik `{editionId}_{categoryId}_{juryId}`; aynı atama iki kez yapılamaz.
- Yalnızca `jury` rolündeki aktif kullanıcılar atanabilir.
- Puan vermiş jüri üyesinin o kategorideki ataması kaldırılamaz.
- Tamamlanmış dönemde atama eklenemez ve kaldırılamaz.
- Atama sonrası jüriye `jury` türünde bildirim gönderilir (FR-NOTIF-02).

## 6. Backend ve güvenlik

- `jury_assignments` oluşturma: `jury.assign`, kimlik biçimi doğrulanır, atanan kullanıcının
  rolü `users` dokümanından `jury` olarak doğrulanır.
- `jury_assignments` silme: `jury.assign`; güncelleme kapalı.
- `jury_assignments` okuma: `jury.assign` veya atanan jürinin kendisi.
- `users` okuma: `jury.assign` yetkisi jüri listesini görmeye izin verir.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-JURY-01 | Atama kimliği biçimi | Birim testi | |
| T-JURY-02 | Atanmış jüri seçim listesinde çıkmaz | Birim testi | |
| T-JURY-03 | Tamamlanmış dönemde atama değiştirilemez | Birim testi | |
| T-JURY-04 | Direktör jüriyi Kurmaca'ya atar | Manuel | |
| T-JURY-05 | Jüriye bildirim oluşur (Console) | Manuel | |
| T-JURY-06 | Aynı kategoriye ikinci kez atanacak jüri kalmaz | Manuel | |
| T-JURY-07 | Atama kaldırılır | Manuel | |
| T-JURY-08 | Yapımcı ve jüri menüde Jüri Atama'yı görmez | Manuel | |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-013 - Jüri atama`