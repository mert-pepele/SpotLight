# 06 — Kimlik Doğrulama ve Yetkilendirme

## 1. Yaklaşım

- **Kimlik doğrulama:** Firebase Authentication (e-posta / şifre). Bkz. `prompts/006-authentication.md`.
- **Yetkilendirme:** Rol bazlı ve işlem bazlı. Her kullanıcının tek rolü vardır (`users.role`).
  Her rolün yetkileri `roles/{rol}.permissions` dizisinde **merkezi** olarak tutulur.
- **Backend'de uygulama:** Her okuma/yazma isteği `firestore.rules` tarafından sunucuda
  denetlenir. Arayüzdeki gizleme yalnızca kullanıcı deneyimi içindir.
- Kurallardaki `can('yetki')` fonksiyonu, kullanıcının rol dokümanındaki yetki listesini okur.
  Admin bir rolün yetkisini değiştirdiğinde (S27) hem arayüz hem backend aynı anda etkilenir.
- Kullanıcı ve rol yönetimi `users.role == 'admin'` kontrolüne bağlıdır; `roles` koleksiyonu
  boş veya hatalı olsa bile admin sistemi düzeltebilir.

## 2. Rol – yetki matrisi

| Yetki | Admin | Direktör | Ön Eleme | Jüri | Yapımcı | İzleyici |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| `user.manage` | ✅ | | | | | |
| `role.manage` | ✅ | | | | | |
| `festival.manage` | ✅ | | | | | |
| `edition.manage` | ✅ | ✅ | | | | |
| `film.own` | | | | | ✅ | |
| `submission.own` | | | | | ✅ | |
| `submission.review` | ✅ | ✅ | ✅ | | | |
| `screening.decide` | | | ✅ | | | |
| `jury.assign` | ✅ | ✅ | | | | |
| `score.submit` | | | | ✅ | | |
| `score.view_all` | ✅ | ✅ | | | | |
| `award.manage` | ✅ | ✅ | | | | |
| `venue.manage` | ✅ | ✅ | | | | |
| `schedule.manage` | ✅ | ✅ | | | | |
| `notification.send` | ✅ | ✅ | ✅ | | | |
| `stats.view` | ✅ | ✅ | | | | |
| `audit.view` | ✅ | | | | | |
| **Toplam** | 13 | 9 | 3 | 1 | 2 | 0 |

Admin; film, başvuru, ön eleme kararı ve puanlama yetkilerine bilerek sahip değildir.
Bu işlemler ilgili rollerin sorumluluğundadır (görev ayrılığı).

## 3. Koleksiyon bazında işlem yetkileri (CRUD)

| Koleksiyon | Okuma | Oluşturma | Güncelleme | Silme |
|---|---|---|---|---|
| users | Sahibi; `user.manage`, `jury.assign`, `stats.view` | Sahibi, yalnızca viewer/filmmaker (BR-01) | Sahibi: profil alanları. Admin: başkasının rolü ve aktifliği (BR-13) | Yok |
| roles | Herkes | Admin | Admin | Admin |
| permissions | Giriş yapmış | Admin | Admin | Admin |
| festivals | Aktif kullanıcı | `festival.manage` | `festival.manage` | `festival.manage` |
| editions | Aktif kullanıcı (taslak: `edition.manage`) | `edition.manage` | `edition.manage` | `edition.manage`, yalnızca taslak |
| categories | Aktif kullanıcı | `edition.manage` | `edition.manage` | `edition.manage` |
| films | Herkese açık olan; sahibi; `submission.review`, `score.submit`, `schedule.manage` | `film.own`, sahibi, `isPublic = false` | Sahibi (`isPublic` hariç); `screening.decide` (yalnızca `isPublic`) | Sahibi |
| crew_members | Aktif kullanıcı | Filmin sahibi | Filmin sahibi | Filmin sahibi |
| submissions | Sahibi; `submission.review`; seçkideki başvurular tüm aktif kullanıcılar (PDD-017) | Sahibi, taslak, dönem açık (BR-03, BR-04) | Sahibi: taslak düzenleme/gönderme, geri çekme. `screening.decide`: karar (BR-07) | Sahibi, yalnızca taslak (BR-05) |
| screening_reviews | `submission.review`; başvuru sahibi | `screening.decide` (reddetmede not zorunlu) | Yok | Yok |
| jury_assignments | `jury.assign`; atanan jüri | `jury.assign`, yalnızca jüri rolü | Yok | `jury.assign` |
| scores | `score.view_all`; puanı veren jüri (BR-10) | `score.submit`, atanmış, seçki, `judging`, puanlar 1–10 (BR-08, BR-09) | Aynı koşullar, yalnızca kendi puanı | Yok |
| awards | Aktif kullanıcı | `award.manage` | `award.manage` | `award.manage` |
| venues | Aktif kullanıcı | `venue.manage` | `venue.manage` | `venue.manage` |
| screenings | Aktif kullanıcı | `schedule.manage` | `schedule.manage` | `schedule.manage` |
| favorites | Sahibi | Sahibi (DI-05) | Yok | Sahibi |
| notifications | Alıcı | Kendisine veya `notification.send` | Alıcı (yalnızca `isRead`) | Alıcı |
| audit_logs | `audit.view` | Aktif kullanıcı, kendi adına | Yok | Yok |

## 4. Tasarım kararları

- **Pasif kullanıcı (BR-02):** Kurallardaki tüm yetki fonksiyonları `isActive()` kontrolünü içerir.
  Kullanıcı yalnızca kendi `users` dokümanını okuyabilir; uygulama bu sayede uyarı gösterir.
- **Sorgu uyumu:** Firestore, liste sorgularında kuralın tüm sonuçlar için geçerli olmasını ister.
  Bu yüzden yönetici olmayan kullanıcılar dönemleri `status != draft` filtresiyle, kişisel
  verileri (filmler, başvurular, favoriler, bildirimler) her zaman `ownerId/userId == uid`
  filtresiyle sorgular.
- **Ödüller:** Ödül kayıtları aktif kullanıcılara okunurdur; kazananlar arayüzde yalnızca dönem
  `completed` olduğunda gösterilir (FR-AWD-03). Ödül bilgisi gizli veri sayılmamıştır.
- **Jüri ve kategori:** Jüri seçki başvurularını okuyabilir; puan verme ise yalnızca atandığı
  kategoride kurallarla zorunlu tutulur (`jury_assignments` varlık kontrolü).
- **Seçki listesi (PDD-017):** `shortlisted` durumundaki başvurular tüm aktif kullanıcılara
  okunurdur; Keşfet ekranı dönem ve kategori filtrelerini bu veriden üretir. Taslak, gönderilmiş,
  geri çekilmiş ve reddedilmiş başvurular yalnızca sahibine ve `submission.review` yetkisine açıktır.
- **Film bağlantısı:** Firestore alan bazında okuma kısıtı desteklemez; seçkideki filmlerin
  `videoUrl` alanı teknik olarak aktif kullanıcılara okunurdur. Arayüz bu alanı yalnızca
  sahibine, ön elemeye ve jüriye gösterir (bkz. `prompts/010-films-and-crew.md`).
- **Sorgu çalıştıramayan kurallar:** Gösterim çakışması (BR-12) ve silme öncesi bütünlük
  kontrolleri (DI-06 – DI-08) servis katmanında yapılır; Security Rules bu işlemleri yalnızca
  yetkili rollere açarak sınırlar.

## 5. İlk kurulum

1. Uygulamadan normal bir hesapla kayıt olunur.
2. Firebase Console'da bu kullanıcının `users.role` alanı `admin` yapılır.
3. Admin ile giriş yapılır ve "Rolleri ve yetkileri yükle" butonuna basılır.
   `SeedService`, `lib/core/constants/seed_data.dart` içindeki 6 rolü ve 17 yetkiyi yükler.
4. Diğer roller (Direktör, Ön Eleme, Jüri) Kullanıcı Yönetimi ekranından (S26) atanır.

## 6. Test senaryoları

| No | Senaryo | Yöntem | Beklenen | Sonuç |
|---|---|---|---|---|
| T-AUTHZ-01 | Admin rolleri ve yetkileri yükler | Uygulama | 6 rol, 17 yetki oluşur | ✅ |
| T-AUTHZ-02 | Bir kullanıcı başka kullanıcının `users` dokümanını okur | Rules Playground | Reddedilir | |
| T-AUTHZ-03 | Kayıtta `role: admin` ile `users` dokümanı oluşturulur | Rules Playground | Reddedilir | |
| T-AUTHZ-04 | Giriş yapmamış kullanıcı `roles` okur | Rules Playground | İzin verilir | |
| T-AUTHZ-05 | İzleyici reddedilmiş bir başvuruyu okur | Rules Playground | Reddedilir | |
| T-AUTHZ-06 | Rol bazlı ekran ve işlem testleri | Modül adımlarında | — | PDD-008 – PDD-019 |