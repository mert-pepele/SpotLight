# SpotLight 🎬

Kısa film yapımcılarının festivallere başvurabildiği, jürinin filmleri değerlendirip
puanlayabildiği, izleyicilerin ise gösterim programını takip edebildiği bir festival
yönetim uygulaması.

Proje **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmiştir: her adım önce
dokümante edilmiş, yapay zekâya verilen promptlar `docs/prompts/` altında numaralı olarak
arşivlenmiş ve kod bu dokümanlar referans alınarak üretilmiştir.

## Özellikler

- **Yapımcı:** Film ve ekip bilgisi ekler, filmiyle bir dönemin kategorisine başvurur, başvurusunu gönderir, geri çeker ve sürecini takip eder.
- **Ön Eleme Görevlisi:** Gönderilen başvuruları seçkiye alır veya notla reddeder.
- **Jüri:** Atandığı kategorideki seçki filmlerini 5 kriterde 1–10 arası puanlar.
- **Festival Direktörü:** Dönem ve kategorileri yönetir, jüri atar, puan sıralamasına göre ödül verir, mekan ve gösterim programını hazırlar, istatistikleri izler.
- **Admin:** Festivalleri, kullanıcıları, rolleri ve yetkileri yönetir; denetim kayıtlarını görür.
- **İzleyici:** Gösterim programını, seçki filmlerini ve sonuçları görür, filmleri arar ve favorilere ekler.
- **Herkes:** Bildirimler, profil, koyu tema.

## Teknolojiler

Flutter 3.47 · Dart 3.13 · Firebase Authentication · Cloud Firestore (europe-west3) · Firestore Security Rules · Android

## Ders gereksinimlerinin karşılanması

| Gereksinim | Karşılama | Kanıt |
|---|---|---|
| En az 15 tablo / koleksiyon, ilişkiler ve CRUD | 18 Firestore koleksiyonu, ilişki diyagramı, deterministik kimliklerle bütünlük kuralları | [04-database-design.md](docs/04-database-design.md) |
| En az 15 ekran, navigasyon, backend bağlantısı | 28 ekran; her veri ekranında yükleniyor / hata / boş durumları; farklı ekran boyutlarına uyumlu | [02 §12](docs/02-functional-requirements.md), [05-ui-ux-guidelines.md](docs/05-ui-ux-guidelines.md) |
| Online backend, mock veri yok | Firebase Authentication + Cloud Firestore | `lib/firebase_options.dart`, `lib/services/` |
| Kimlik doğrulama | Kayıt, giriş, çıkış, oturumun korunması, şifre sıfırlama, pasif hesap kontrolü | [modules/auth.md](docs/modules/auth.md) |
| Rol bazlı yetkilendirme | 6 rol, 17 yetki; menü ve ekranlar yetkiye göre | [06 §2](docs/06-authentication-authorization.md), [modules/role.md](docs/modules/role.md) |
| İşlem (CRUD) bazlı yetkilendirme, backend'de | Her koleksiyon için okuma / oluşturma / güncelleme / silme kuralları `firestore.rules` içinde | [06 §3](docs/06-authentication-authorization.md), [firestore.rules](firestore.rules), [07 §4](docs/07-test-report.md) |
| Merkezi rol ve yetki yönetimi | Yetkiler `roles` koleksiyonunda; Admin S26'da rol atar, S27'de yetkileri açıp kapatır; arayüz ve Security Rules aynı veriyi kullanır | [modules/role.md](docs/modules/role.md) |
| Mobil platform | Android (API 37 emülatörde test edildi) | — |
| PDD dokümantasyonu | `docs/` (genel dokümanlar), `docs/modules/` (13 modül), `docs/prompts/` (21 prompt), `AGENTS.md` | [Prompt arşivi](docs/prompts/README.md) |

## Kullanıcı rolleri

| Rol | Kod | Yetki sayısı | Kayıtta seçilebilir |
|---|---|:-:|:-:|
| Admin | `admin` | 13 | |
| Festival Direktörü | `director` | 9 | |
| Ön Eleme Görevlisi | `screener` | 3 | |
| Jüri | `jury` | 1 | |
| Yapımcı | `filmmaker` | 2 | ✅ |
| İzleyici | `viewer` | 0 | ✅ |

Diğer roller Admin tarafından Kullanıcı Yönetimi ekranından atanır. Rol–yetki matrisi:
[06-authentication-authorization.md](docs/06-authentication-authorization.md).

## Mimari

```
Ekran (StatefulWidget + setState)  →  Service  →  Firebase (Auth, Firestore)
                                                     ↑
                                          firestore.rules (yetki kontrolü)
```

```
lib/
├── core/        constants (roller, yetkiler, durumlar, koleksiyonlar), theme, utils
├── models/      18 koleksiyonun Dart modelleri
├── services/    Firebase erişimi ve iş kuralları (18 servis)
├── screens/     28 ekran, modül klasörleri hâlinde
└── widgets/     ortak bileşenler ve diyaloglar
```

Ayrıntılar: [03-technical-architecture.md](docs/03-technical-architecture.md)

## Gereksinim izlenebilirliği

| Modül | Gereksinimler | Ekranlar | Prompt | Modül dokümanı | Otomatik testler |
|---|---|---|---|---|---|
| AUTH | FR-AUTH-01–06, BR-01, BR-02 | S01–S03 | PDD-006 | [auth.md](docs/modules/auth.md) | `widget_test`, `validators_test` |
| USER | FR-USER-01–05, BR-13 | S05, S06, S26 | PDD-008, 018 | [user.md](docs/modules/user.md) | `user_test` |
| ROLE | FR-ROLE-01–04, NFR-02 | S04, S27 | PDD-007, 008, 019 | [role.md](docs/modules/role.md) | `seed_data_test`, `menu_test`, `role_stats_test`, `authorization_matrix_test` |
| FEST | FR-FEST-01–06, BR-14 | S08–S10 | PDD-009 | [festival.md](docs/modules/festival.md) | `festival_test`, `models_test` |
| FILM | FR-FILM-01–04, BR-06, BR-15 | S11–S13 | PDD-010 | [film.md](docs/modules/film.md) | `film_test` |
| SUB | FR-SUB-01–06, BR-03–05 | S14, S15 | PDD-011 | [submission.md](docs/modules/submission.md) | `submission_test` |
| SCR | FR-SCR-01–02, BR-07 | S16, S17 | PDD-012 | [screening.md](docs/modules/screening.md) | `screening_test` |
| JURY | FR-JURY-01–04, BR-08–10 | S18–S20 | PDD-013, 014 | [jury.md](docs/modules/jury.md) | `jury_test`, `score_test` |
| AWD | FR-AWD-01–03, BR-11 | S21, S09 | PDD-015 | [award.md](docs/modules/award.md) | `award_test` |
| PROG | FR-PROG-01–03, BR-12 | S22, S23 | PDD-016 | [program.md](docs/modules/program.md) | `program_test` |
| DISC | FR-DISC-01–02 | S24, S25 | PDD-017 | [discover.md](docs/modules/discover.md) | `discover_test` |
| NOTIF | FR-NOTIF-01–02 | S07, S04 | PDD-012, 018 | [notification.md](docs/modules/notification.md) | Manuel |
| STAT | FR-STAT-01–02 | S28 | PDD-012, 019 | [statistics.md](docs/modules/statistics.md) | `role_stats_test` |

İş kurallarının (BR-01 – BR-15) backend kuralı ve test eşleşmesi: [07-test-report.md §5](docs/07-test-report.md).

## Testler

| Seviye | Sayı | Sonuç |
|---|:-:|---|
| Otomatik (birim + widget) | 98 | `flutter test` — tümü geçti |
| Manuel (emülatör, 6 rol) | 67 | [07-test-report.md §3](docs/07-test-report.md) |
| Security Rules (Rules Playground) | 11 | [07-test-report.md §4](docs/07-test-report.md) |


## Kurulum ve çalıştırma

Gereksinimler: Flutter 3.47+, Android SDK, bir Android emülatörü veya cihaz.

```bash
git clone https://github.com/mert-pepele/SpotLight.git
cd SpotLight
flutter pub get
flutter run
```

Uygulama, repodaki Firebase yapılandırmasıyla (`lib/firebase_options.dart`,
`android/app/google-services.json`) çevrimiçi proje veritabanına bağlanır. Bu dosyalardaki API
anahtarı gizli değildir; veri erişimi Security Rules ile korunur.

Kendi Firebase projenizle çalıştırmak için:

1. Firebase'de Email/Password kimlik doğrulamasını ve Cloud Firestore'u açın.
2. `flutterfire configure --platforms=android`
3. `firebase deploy --only firestore:rules`
4. İlk admin hesabını oluşturun: [06 §5 İlk kurulum](docs/06-authentication-authorization.md)

## Demo hesapları

Test verisi ("SpotLight 2027" dönemi; seçkiye kalan, reddedilen ve geri çekilen başvurular;
ödüller, mekanlar ve gösterim programı) canlı veritabanında hazırdır. Her rol için bir test
hesabı vardır:

| Rol | Hesap |
|---|---|
| Admin | `...+admin` |
| Festival Direktörü | `...+director` |
| Ön Eleme Görevlisi | `...+screener` |
| Jüri | `...+jury` |
| Yapımcı | `...+filmmaker` |
| İzleyici | `...+viewer` |

Güvenlik gereği (AGENTS.md kural 9) e-posta adresleri ve şifreler repoda tutulmaz;
değerlendirme için ayrıca paylaşılır.

## Dokümantasyon

- [Geliştirme planı](docs/00-development-plan.md)
- [Proje genel bakışı](docs/01-project-overview.md)
- [Fonksiyonel gereksinimler](docs/02-functional-requirements.md)
- [Teknik mimari](docs/03-technical-architecture.md)
- [Veritabanı tasarımı](docs/04-database-design.md)
- [Arayüz ve kullanıcı deneyimi rehberi](docs/05-ui-ux-guidelines.md)
- [Kimlik doğrulama ve yetkilendirme](docs/06-authentication-authorization.md)
- [Test raporu](docs/07-test-report.md)
- [Modül dokümanları](docs/modules/README.md)
- [PDD prompt arşivi](docs/prompts/README.md)
- [Yapay zekâ geliştirme kuralları](AGENTS.md)