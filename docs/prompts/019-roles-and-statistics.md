# PDD-019 — Rol ve Yetki Yönetimi, İstatistikler

## 1. Prompt kimliği

- Prompt ID: PDD-019
- Prompt sürümü: 1.0.0
- Modül: ROLE, STAT
- Ekranlar: S27 Rol ve Yetki Yönetimi, S28 İstatistikler
- Önceki adımlar: PDD-007 (rol–yetki matrisi, Security Rules), PDD-012 (denetim kaydı), PDD-018 (kullanıcı yönetimi)

## 2. Amaç ve kapsam

Admin'in rolleri, her rolün kullanıcı sayısını ve yetkilerini görmesini; yetkileri açıp kapatarak
merkezi yetki matrisini uygulama içinden yönetmesini sağla. Admin ve Direktör için dönem bazında
başvuru, jüri puanlama ve kullanıcı istatistiklerini; `audit.view` yetkisi olanlar için son denetim
kayıtlarını gösteren istatistik ekranını yaz.

## 3. Veri

- `roles` (okuma, `permissions` güncelleme, varsayılana döndürme — yalnızca Admin)
- `permissions` (yetki adları ve açıklamaları)
- `users` (rol başına kullanıcı sayısı)
- `submissions`, `jury_assignments`, `scores` (dönem bazında sayımlar)
- `audit_logs` (`role_permissions_changed`, `roles_reset` yazma; son 20 kaydı okuma)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S27 | Roller sırayla kart olarak listelenir: ad, kullanıcı sayısı, yetki sayısı. Kart açılınca 17 yetki onay kutusu olarak görünür; değişiklik "kaydedilmedi" olarak işaretlenir, Kaydet / Vazgeç butonları etkinleşir. Admin rolünde `user.manage` ve `role.manage` kilitlidir. "Varsayılanlara dön" onay sonrası seed verisini yeniden yükler. Roller yoksa boş durumda yükleme butonu gösterilir. |
| S28 | Dönem seçimi; duruma göre başvuru sayıları, kategoriye göre başvuru sayıları (taslaklar hariç), jüri üyesi ve kategori bazında puanlama ilerlemesi, rollere göre kullanıcı sayıları ve pasif kullanıcı sayısı. `audit.view` yetkisi varsa son 20 denetim kaydı. |

## 5. İş kuralları

- FR-ROLE-03: Yetkiler yalnızca `roles/{rol}.permissions` dizisinde tutulur. Security Rules her
  istekte bu diziyi okuduğu için değişiklik sunucu tarafında hemen geçerli olur; arayüz menüsü
  kullanıcının bir sonraki girişinde güncellenir. Admin kendi rolünü düzenlerse oturumu yeniden yüklenir.
- Admin rolünden `user.manage` ve `role.manage` kaldırılamaz (yönetim ekranlarına erişim kaybolmaması için).
- Yalnızca tanımlı 17 yetki kodu kaydedilebilir; yetkiler sabit sırada saklanır.
- FR-STAT-02: Rol yetkisi değişikliği (eklenen/kaldırılan kodlarla) ve varsayılana dönüş denetim kaydına yazılır.
- Jüri ilerlemesinde yalnızca ilgili kategorinin `shortlisted` başvuruları ve o jürinin puanları sayılır.

## 6. Backend ve güvenlik

- `roles` ve `permissions` yazma: `isAdmin()`.
- `stats.view` yetkisi `submissions`, `jury_assignments` ve `scores` okumasına eklendi; böylece
  istatistik yetkisi başka bir role verildiğinde ekran backend'de de çalışır. Bu yetki tüm puanları
  gösterdiği için varsayılan olarak yalnızca Admin ve Direktör'dedir (BR-10).
- `audit_logs` okuma: `audit.view`.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-ROLE-01 | Admin rolünden kilitli yetkiler kaldırılamaz | Birim testi | ✅ |
| T-ROLE-02 | Tanımsız yetki reddedilir | Birim testi | ✅ |
| T-ROLE-03 | Geçerli yetki listesi kabul edilir | Birim testi | ✅ |
| T-ROLE-04 | Yetki farkı ve sıralama | Birim testi | ✅ |
| T-STAT-01 | Başvurular duruma ve kategoriye göre sayılır | Birim testi | ✅ |
| T-STAT-02 | Jüri ilerlemesi yalnızca seçki filmleriyle hesaplanır | Birim testi | ✅ |
| T-STAT-03 | Kullanıcılar rollere göre sayılır | Birim testi | ✅ |
| T-ROLE-05 | Admin rolleri, kullanıcı sayılarını ve yetkileri görür; Admin'in kilitli yetkileri değiştirilemez | Manuel | ✅ |
| T-ROLE-06 | Direktör'den `venue.manage` kaldırılır; Direktör tekrar girişte Mekan Yönetimi'ni görmez; yetki geri verilince görür | Manuel | ✅ |
| T-ROLE-07 | Direktör oturumu açıkken `roles/director` dizisinden `venue.manage` Console'da kaldırılır; mekan kaydetme sunucu tarafından reddedilir | Manuel | ✅ |
| T-ROLE-08 | "Varsayılanlara dön" matrisi geri yükler, denetim kaydı oluşur | Manuel | ✅ |
| T-STAT-04 | Admin ve Direktör istatistikleri görür; dönem değiştirilince sayılar güncellenir | Manuel | ✅ |
| T-STAT-05 | Son denetim kayıtları yalnızca Admin'de görünür | Manuel | ✅ |

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 90 test geçti
- Security Rules: `firebase deploy --only firestore:rules`
- Commit: `PDD-019 - Rol ve yetki yönetimi, istatistikler`