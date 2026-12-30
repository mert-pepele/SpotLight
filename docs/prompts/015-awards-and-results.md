# PDD-015 — Ödül Yönetimi ve Sonuçlar

## 1. Prompt kimliği

- Prompt ID: PDD-015
- Prompt sürümü: 1.0.0
- Modül: AWD, NOTIF
- Ekranlar: S21 Ödül Yönetimi, S09 Dönem Detayı (ödüller bölümü)
- Önceki adımlar: PDD-009 (dönem durumları), PDD-014 (puanlar)

## 2. Amaç ve kapsam

Direktör ve Admin'in seçki filmlerinin jüri puan sıralamasını görmesini, ödül tanımlamasını,
kazanan seçmesini ve sonuçları yayınlayarak dönemi tamamlamasını sağla. Tamamlanan dönemin
ödüllerini tüm kullanıcılara göster ve katılımcıları bilgilendir.

## 3. Veri

- Okuma: `editions`, `categories`, `submissions` (seçki), `scores` (`score.view_all`), `awards`
- Yazma: `awards` (CRUD), `editions.status` (completed), `audit_logs` (`award_decided`,
  `edition_status_changed`), `notifications` (`result`)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S21 | Dönem seçimi (varsayılan: jürideki). Kategori bazında puan sıralaması: sıra, film, jüri sayısı, ortalama. Ödül listesi: ad, kategori, kazanan. Ödüle dokununca: kazananı seç / düzenle / sil. Kazanan seçiminde yalnızca ödülün kategorisindeki seçki filmleri (genel ödülde tümü) ortalamalarıyla listelenir. Jüri aşamasında "Sonuçları yayınla". Tamamlanmış dönemde salt okunur. |
| S09 | Dönem tamamlandıysa ödüller ve kazananlar herkese gösterilir. |

## 5. İş kuralları

- FR-AWD-02: Ortalama = filmin aldığı jüri puanı ortalamalarının ortalaması.
- BR-11: Ödül yalnızca ilgili dönemin seçkideki bir filmine verilir; kategori ödülü yalnızca o
  kategorideki filme verilir.
- Ödülün kategorisi değiştirilirse önceki kazanan temizlenir.
- FR-AWD-03: Ödüller dönem `completed` olduğunda arayüzde herkese gösterilir.
- Sonuçların yayınlanması geri alınamaz; tamamlanmış dönemde ödüller ve puanlar değiştirilemez.
- Yayında katılımcılara "Sonuçlar açıklandı", kazananlara ödül bildirimi gönderilir.

## 6. Backend ve güvenlik

- `awards` yazma: `award.manage` (Admin, Direktör); okuma: aktif kullanıcılar
  (bkz. `06-authentication-authorization.md` §4 tasarım kararı).
- `scores` toplu okuma: `score.view_all`.
- `scores` güncelleme kuralı dönem `judging` dışında reddettiği için sonuçlar yayınlandıktan sonra
  puanlar backend'de de kilitlenir.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-AWD-01 | Sıralama ortalamaya göre yapılır | Birim testi | |
| T-AWD-02–05 | Kazanan seçimi kuralları | Birim testi | |
| T-AWD-06 | Tamamlanmış dönemde ödüller kilitlenir | Birim testi | |
| T-AWD-07 | Direktör puan sıralamasını görür | Manuel | |
| T-AWD-08 | Kategori ve genel ödül eklenir, kazanan seçilir | Manuel | |
| T-AWD-09 | Sonuçlar yayınlanır; dönem "Tamamlandı" olur | Manuel | |
| T-AWD-10 | Yapımcıya sonuç ve ödül bildirimleri oluşur (Console) | Manuel | |
| T-AWD-11 | İzleyici dönem detayında ödülleri görür | Manuel | |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-015 - Ödül yönetimi ve sonuçların yayınlanması`