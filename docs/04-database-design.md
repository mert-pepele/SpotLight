# 04 — Veritabanı Tasarımı

Veritabanı: **Cloud Firestore**. Tüm koleksiyonlar üst seviyededir.
Tip gösterimi: `string`, `number`, `bool`, `timestamp`, `array<string>`.
`*` zorunlu alanı, `?` boş bırakılabilir alanı gösterir.

## 1. Koleksiyon listesi

| No | Koleksiyon | Amaç | Doküman kimliği |
|---|---|---|---|
| 1 | `users` | Kullanıcı profili, rolü ve ayarları | Firebase Auth `uid` |
| 2 | `roles` | Roller ve sahip oldukları yetkiler | Rol kodu (`admin`, `director` ...) |
| 3 | `permissions` | Yetki kataloğu | Yetki kodu (`edition.manage` ...) |
| 4 | `festivals` | Festival bilgisi | Otomatik |
| 5 | `editions` | Festivalin yıllık dönemi | Otomatik |
| 6 | `categories` | Dönemin yarışma kategorileri | Otomatik |
| 7 | `films` | Yapımcının filmleri | Otomatik |
| 8 | `crew_members` | Film ekip üyeleri | Otomatik |
| 9 | `submissions` | Filmin döneme başvurusu | `{filmId}_{editionId}` |
| 10 | `screening_reviews` | Ön eleme kararı | `{submissionId}` |
| 11 | `jury_assignments` | Jürinin kategoriye ataması | `{editionId}_{categoryId}_{juryId}` |
| 12 | `scores` | Jüri puanı | `{submissionId}_{juryId}` |
| 13 | `awards` | Ödüller ve kazananlar | Otomatik |
| 14 | `venues` | Gösterim mekanları | Otomatik |
| 15 | `screenings` | Gösterim programı | Otomatik |
| 16 | `favorites` | Kullanıcının favori filmleri | `{userId}_{filmId}` |
| 17 | `notifications` | Uygulama içi bildirimler | Otomatik |
| 18 | `audit_logs` | Kritik işlemlerin denetim kaydı | Otomatik |

Toplam: **18 koleksiyon** (ders gereksinimi: en az 15).

## 2. Koleksiyon alanları

### 2.1 `users`

| Alan | Tip | Açıklama |
|---|---|---|
| fullName* | string | Ad soyad |
| email* | string | E-posta |
| role* | string | `roles` doküman kimliği |
| isActive* | bool | Pasif kullanıcı hiçbir veriye erişemez (BR-02) |
| bio? | string | Biyografi |
| city? | string | Şehir |
| notificationsEnabled* | bool | Bildirim tercihi (varsayılan `true`) |
| darkMode* | bool | Tema tercihi (varsayılan `false`) |
| createdAt* | timestamp | |
| updatedAt* | timestamp | |

### 2.2 `roles`

| Alan | Tip | Açıklama |
|---|---|---|
| name* | string | Görünen ad (ör. "Festival Direktörü") |
| description* | string | Rolün sorumluluğu |
| permissions* | array\<string> | `permissions` doküman kimlikleri |
| selfRegister* | bool | Kayıtta seçilebilir mi (yalnızca `viewer`, `filmmaker` için `true`) |
| order* | number | Listeleme sırası |

### 2.3 `permissions`

| Alan | Tip | Açıklama |
|---|---|---|
| name* | string | Görünen ad |
| description* | string | Ne işe yaradığı |
| module* | string | İlgili modül kodu (FEST, SUB ...) |

### 2.4 `festivals`

| Alan | Tip | Açıklama |
|---|---|---|
| name* | string | Festival adı |
| city* | string | Şehir |
| description* | string | Tanıtım metni |
| logoUrl? | string | Logo bağlantısı |
| createdBy* | string | `users` kimliği |
| createdAt*, updatedAt* | timestamp | |

### 2.5 `editions`

| Alan | Tip | Açıklama |
|---|---|---|
| festivalId* | string | `festivals` kimliği |
| festivalName* | string | Listelerde gösterim için kopya |
| year* | number | Ör. 2027 |
| title* | string | Ör. "SpotLight 2027" |
| status* | string | `draft`, `open`, `screening`, `judging`, `completed` |
| submissionStart*, submissionEnd* | timestamp | Başvuru aralığı |
| festivalStart*, festivalEnd* | timestamp | Festival tarihleri |
| createdBy* | string | `users` kimliği |
| createdAt*, updatedAt* | timestamp | |

### 2.6 `categories`

| Alan | Tip | Açıklama |
|---|---|---|
| editionId* | string | `editions` kimliği |
| name* | string | Ör. "Kurmaca" |
| description? | string | |
| maxDurationMinutes* | number | Kategoriye kabul edilen en uzun süre |
| createdAt* | timestamp | |

### 2.7 `films`

| Alan | Tip | Açıklama |
|---|---|---|
| ownerId* | string | Yapımcının `users` kimliği |
| ownerName* | string | Kopya |
| title* | string | Film adı |
| synopsis* | string | Özet |
| durationMinutes* | number | Süre |
| productionYear* | number | Yapım yılı |
| language* | string | Dil |
| genre* | string | Tür (dram, komedi, belgesel ...) |
| posterUrl? | string | Poster görsel bağlantısı |
| videoUrl* | string | Gizli Vimeo/YouTube bağlantısı (BR-15) |
| isPublic* | bool | Seçkiye kaldığında `true` olur; herkes görebilir |
| createdAt*, updatedAt* | timestamp | |

### 2.8 `crew_members`

| Alan | Tip | Açıklama |
|---|---|---|
| filmId* | string | `films` kimliği |
| ownerId* | string | Filmin sahibi (yetki kontrolü için kopya) |
| fullName* | string | Ad soyad |
| job* | string | Görev (Yönetmen, Senarist, Görüntü Yönetmeni ...) |
| order* | number | Listeleme sırası |

### 2.9 `submissions`

| Alan | Tip | Açıklama |
|---|---|---|
| filmId* | string | `films` kimliği |
| filmTitle* | string | Kopya |
| ownerId* | string | Yapımcının `users` kimliği |
| editionId* | string | `editions` kimliği |
| editionTitle* | string | Kopya |
| categoryId* | string | `categories` kimliği |
| categoryName* | string | Kopya |
| status* | string | `draft`, `submitted`, `withdrawn`, `shortlisted`, `rejected` |
| submittedAt? | timestamp | Gönderilme zamanı |
| decidedAt? | timestamp | Ön eleme kararı zamanı |
| createdAt*, updatedAt* | timestamp | |

### 2.10 `screening_reviews`

| Alan | Tip | Açıklama |
|---|---|---|
| submissionId* | string | `submissions` kimliği |
| editionId* | string | `editions` kimliği |
| screenerId* | string | `users` kimliği |
| screenerName* | string | Kopya |
| decision* | string | `shortlisted` veya `rejected` |
| note? | string | Reddetme kararında zorunlu (BR-07) |
| createdAt* | timestamp | |

### 2.11 `jury_assignments`

| Alan | Tip | Açıklama |
|---|---|---|
| editionId* | string | `editions` kimliği |
| categoryId* | string | `categories` kimliği |
| categoryName* | string | Kopya |
| juryId* | string | Jüri rolündeki `users` kimliği |
| juryName* | string | Kopya |
| assignedBy* | string | Atamayı yapan direktör |
| createdAt* | timestamp | |

### 2.12 `scores`

| Alan | Tip | Açıklama |
|---|---|---|
| submissionId* | string | `submissions` kimliği |
| editionId* | string | `editions` kimliği |
| categoryId* | string | `categories` kimliği |
| juryId* | string | `users` kimliği |
| story*, direction*, cinematography*, sound*, impact* | number | 1–10 arası kriter puanları |
| average* | number | Beş kriterin ortalaması |
| comment? | string | Jüri yorumu |
| createdAt*, updatedAt* | timestamp | |

### 2.13 `awards`

| Alan | Tip | Açıklama |
|---|---|---|
| editionId* | string | `editions` kimliği |
| categoryId? | string | Kategoriye özel ödülse `categories` kimliği |
| name* | string | Ör. "En İyi Kısa Film" |
| winnerSubmissionId? | string | Kazanan `submissions` kimliği |
| winnerFilmTitle? | string | Kopya |
| createdAt*, updatedAt* | timestamp | |

### 2.14 `venues`

| Alan | Tip | Açıklama |
|---|---|---|
| name* | string | Salon adı |
| address* | string | Adres |
| capacity* | number | Kapasite |
| createdAt* | timestamp | |

### 2.15 `screenings`

| Alan | Tip | Açıklama |
|---|---|---|
| editionId* | string | `editions` kimliği |
| filmId* | string | `films` kimliği |
| filmTitle* | string | Kopya |
| venueId* | string | `venues` kimliği |
| venueName* | string | Kopya |
| startTime* | timestamp | Başlangıç zamanı |
| durationMinutes* | number | Çakışma kontrolü için (BR-12) |
| createdAt* | timestamp | |

### 2.16 `favorites`

| Alan | Tip | Açıklama |
|---|---|---|
| userId* | string | `users` kimliği |
| filmId* | string | `films` kimliği |
| filmTitle* | string | Kopya |
| posterUrl? | string | Kopya |
| createdAt* | timestamp | |

### 2.17 `notifications`

| Alan | Tip | Açıklama |
|---|---|---|
| userId* | string | Alıcı `users` kimliği |
| title* | string | Başlık |
| message* | string | İçerik |
| type* | string | `submission`, `jury`, `role`, `result`, `system` |
| isRead* | bool | Okundu bilgisi |
| createdAt* | timestamp | |

### 2.18 `audit_logs`

| Alan | Tip | Açıklama |
|---|---|---|
| actorId* | string | İşlemi yapan `users` kimliği |
| actorName* | string | Kopya |
| action* | string | `role_changed`, `user_deactivated`, `screening_decided`, `edition_status_changed`, `award_decided`, `role_permissions_changed`, `roles_reset` |
| targetCollection* | string | Etkilenen koleksiyon |
| targetId* | string | Etkilenen doküman |
| details* | string | Kısa açıklama |
| createdAt* | timestamp | |

## 3. İlişkiler

| İlişki | Tür | Referans alanı |
|---|---|---|
| roles → users | 1–N | `users.role` |
| roles ↔ permissions | N–N | `roles.permissions[]` |
| festivals → editions | 1–N | `editions.festivalId` |
| editions → categories | 1–N | `categories.editionId` |
| users → films | 1–N | `films.ownerId` |
| films → crew_members | 1–N | `crew_members.filmId` |
| films → submissions | 1–N | `submissions.filmId` |
| editions → submissions | 1–N | `submissions.editionId` |
| categories → submissions | 1–N | `submissions.categoryId` |
| submissions → screening_reviews | 1–1 | `screening_reviews` kimliği = `submissionId` |
| users + categories → jury_assignments | N–N | `juryId`, `categoryId` |
| submissions → scores | 1–N | `scores.submissionId` |
| users → scores | 1–N | `scores.juryId` |
| editions → awards | 1–N | `awards.editionId` |
| submissions → awards | 1–N | `awards.winnerSubmissionId` |
| venues → screenings | 1–N | `screenings.venueId` |
| films → screenings | 1–N | `screenings.filmId` |
| users ↔ films (favori) | N–N | `favorites.userId`, `favorites.filmId` |
| users → notifications | 1–N | `notifications.userId` |
| users → audit_logs | 1–N | `audit_logs.actorId` |

```mermaid
erDiagram
    ROLES ||--o{ USERS : "rol"
    PERMISSIONS }o--o{ ROLES : "yetki"
    FESTIVALS ||--o{ EDITIONS : "dönem"
    EDITIONS ||--o{ CATEGORIES : "kategori"
    USERS ||--o{ FILMS : "sahip"
    FILMS ||--o{ CREW_MEMBERS : "ekip"
    FILMS ||--o{ SUBMISSIONS : "başvuru"
    EDITIONS ||--o{ SUBMISSIONS : "alır"
    CATEGORIES ||--o{ SUBMISSIONS : "içerir"
    SUBMISSIONS ||--o| SCREENING_REVIEWS : "karar"
    USERS ||--o{ JURY_ASSIGNMENTS : "jüri"
    CATEGORIES ||--o{ JURY_ASSIGNMENTS : "atama"
    SUBMISSIONS ||--o{ SCORES : "puan"
    USERS ||--o{ SCORES : "verir"
    EDITIONS ||--o{ AWARDS : "ödül"
    SUBMISSIONS ||--o{ AWARDS : "kazanır"
    VENUES ||--o{ SCREENINGS : "salon"
    FILMS ||--o{ SCREENINGS : "gösterim"
    EDITIONS ||--o{ SCREENINGS : "program"
    USERS ||--o{ FAVORITES : "favori"
    FILMS ||--o{ FAVORITES : "favorilenir"
    USERS ||--o{ NOTIFICATIONS : "alır"
    USERS ||--o{ AUDIT_LOGS : "yapar"
```

## 4. Veri bütünlüğü kuralları

| Kod | Kural | Nasıl sağlanır |
|---|---|---|
| DI-01 | Bir film bir döneme yalnızca bir kez başvurur (BR-04) | `submissions` kimliği `{filmId}_{editionId}`; Security Rules var olan dokümanın yeniden oluşturulmasını engeller |
| DI-02 | Bir başvurunun tek ön eleme kararı olur | `screening_reviews` kimliği = `submissionId` |
| DI-03 | Bir jüri bir başvuruya tek puan verir (BR-09) | `scores` kimliği `{submissionId}_{juryId}` |
| DI-04 | Bir jüri aynı kategoriye iki kez atanmaz | `jury_assignments` kimliği `{editionId}_{categoryId}_{juryId}` |
| DI-05 | Bir film iki kez favorilenmez | `favorites` kimliği `{userId}_{filmId}` |
| DI-06 | Başvurusu olan film silinemez | `FilmService` silmeden önce `submissions` sorgular |
| DI-07 | Başvurusu olan kategori ve dönem silinemez | `EditionService` silmeden önce kontrol eder |
| DI-08 | Gösterimi olan mekan silinemez | `VenueService` silmeden önce kontrol eder |
| DI-09 | Film silinince ekip üyeleri de silinir | `FilmService` toplu silme (batch) yapar; favori yalnızca seçki filmine eklenir ve seçki filmi silinemez (DI-06) |
| DI-10 | Puan alanları 1–10 arasındadır | Formda validasyon + Security Rules |
| DI-11 | Zaman alanları sunucu saatiyle yazılır | `FieldValue.serverTimestamp()` |

**Kopya (denormalize) alanlar:** `filmTitle`, `categoryName`, `venueName` gibi alanlar
listelerde ek sorgu yapmamak için kayıt anında kopyalanır.

## 5. Yetki kataloğu (`permissions`)

| Kod | Ad | Modül |
|---|---|---|
| `user.manage` | Kullanıcıları yönetme | USER |
| `role.manage` | Rol ve yetkileri yönetme | ROLE |
| `festival.manage` | Festival oluşturma ve düzenleme | FEST |
| `edition.manage` | Dönem ve kategori yönetimi | FEST |
| `film.own` | Kendi filmlerini yönetme | FILM |
| `submission.own` | Kendi başvurularını yönetme | SUB |
| `submission.review` | Tüm başvuruları görüntüleme | SUB |
| `screening.decide` | Ön eleme kararı verme | SCR |
| `jury.assign` | Jüri atama | JURY |
| `score.submit` | Puan verme | JURY |
| `score.view_all` | Tüm puanları görme | JURY |
| `award.manage` | Ödül yönetimi | AWD |
| `venue.manage` | Mekan yönetimi | PROG |
| `schedule.manage` | Gösterim programı yönetimi | PROG |
| `notification.send` | Başka kullanıcıya bildirim oluşturma | NOTIF |
| `stats.view` | İstatistikleri görme | STAT |
| `audit.view` | Denetim kayıtlarını görme | STAT |

Rollerin bu yetkilere dağılımı `06-authentication-authorization.md` (PDD-007) dosyasındadır.

## 6. Koleksiyon – ekran eşleştirmesi

| Koleksiyon | Okunduğu ekranlar | Yazıldığı ekranlar |
|---|---|---|
| `users` | S04, S05, S18, S26, S28 | S03, S05, S06, S26 |
| `roles` | S03, S04, S27 | S27 |
| `permissions` | S27 | — (ilk kurulumda yüklenir) |
| `festivals` | S08, S09 | S08 |
| `editions` | S08, S09, S16, S18, S21, S23, S28 | S10 |
| `categories` | S09, S10, S13, S18 | S10 |
| `films` | S11, S13, S24 | S12, S17 |
| `crew_members` | S13 | S12 |
| `submissions` | S14, S15, S16, S19, S21, S28 | S13, S14, S17 |
| `screening_reviews` | S15, S17 | S17 |
| `jury_assignments` | S18, S19 | S18 |
| `scores` | S19, S20, S21, S28 | S20 |
| `awards` | S09, S21 | S21 |
| `venues` | S22, S23 | S22 |
| `screenings` | S13, S23 | S23 |
| `favorites` | S13, S25 | S13, S24, S25 |
| `notifications` | S04, S07 | S07, S17, S18, S21, S26 |
| `audit_logs` | S28 | S10, S17, S21, S26 |

## 7. Planlanan sorgular

| Ekran | Sorgu |
|---|---|
| S11 Filmlerim | `films` where `ownerId == uid` orderBy `createdAt desc` |
| S14 Başvurularım | `submissions` where `ownerId == uid` orderBy `createdAt desc` |
| S16 Ön Eleme Kuyruğu | `submissions` where `editionId == x` and `status == submitted` |
| S19 Jüri Listesi | `jury_assignments` where `juryId == uid`, ardından `submissions` where `categoryId == x` and `status == shortlisted` |
| S21 Ödül Yönetimi | `scores` where `editionId == x` |
| S23 Gösterim Programı | `screenings` where `editionId == x` orderBy `startTime` |
| S24 Keşfet | `films` where `isPublic == true` |
| S07 Bildirimler | `notifications` where `userId == uid` orderBy `createdAt desc` |

Birden fazla alanla sorgulanan durumlar için gereken bileşik indeksler (composite index),
Firestore ilk sorguda hata mesajıyla oluşturma bağlantısı verdiğinde eklenir ve
`firestore.indexes.json` dosyasına kaydedilir.