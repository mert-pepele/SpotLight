# 01 — Proje Genel Bakışı

## 1. Proje adı

**SpotLight** — Kısa Film Festivali Yönetim Uygulaması

## 2. Amaç

Kısa film yapımcılarının festivallere başvurabildiği, jürinin filmleri değerlendirip
puanlayabildiği, izleyicilerin ise gösterim programını takip edebildiği bir festival
yönetim uygulaması geliştirmek.

## 3. Çözülen problem

Küçük ve bağımsız kısa film festivalleri başvuruları genellikle e-posta, form ve
tablolar üzerinden yürütür. Bu durumda:

- Yapımcılar başvurularının hangi aşamada olduğunu bilemez.
- Ön eleme ve jüri değerlendirmeleri farklı dosyalara dağılır.
- Jüri üyelerinin hangi filmi puanladığı ve puanların gizliliği takip edilemez.
- İzleyiciler güncel gösterim programına tek bir yerden ulaşamaz.

SpotLight bu süreci tek bir mobil uygulamada, rol bazlı yetkilendirmeyle toplar.

## 4. Kullanıcı rolleri

| Rol | Kod | Sorumluluk |
|---|---|---|
| Admin | `admin` | Sistemin genel yönetimi; kullanıcılar, roller ve yetkiler |
| Festival Direktörü | `director` | Festival dönemleri, kategoriler, jüri atamaları, ödüller, mekanlar ve gösterim programı |
| Ön Eleme Görevlisi | `screener` | Gönderilen başvuruları inceleyip seçkiye alır veya reddeder |
| Jüri | `jury` | Kendisine atanan kategorideki seçki filmlerini puanlar |
| Yapımcı | `filmmaker` | Filmlerini oluşturur ve festivallere başvurur |
| İzleyici | `viewer` | Programı, seçki filmlerini ve sonuçları görüntüler, favori ekler |

Kayıt sırasında kullanıcı yalnızca **İzleyici** veya **Yapımcı** rolünü seçebilir.
Diğer roller Admin tarafından atanır.

## 5. Ana iş akışı

```
[Direktör]     Festival dönemi ve kategorileri oluşturur → dönemi başvuruya açar
     ↓
[Yapımcı]      Film oluşturur → başvuru hazırlar (taslak) → başvuruyu gönderir
     ↓
[Direktör]     Başvuru süresi bitince dönemi "ön eleme" aşamasına geçirir
     ↓
[Ön Eleme]     Başvuruları inceler → seçkiye alır / reddeder
     ↓
[Direktör]     Jüri üyelerini kategorilere atar → dönemi "jüri" aşamasına geçirir
     ↓
[Jüri]         Seçki filmlerini kriter bazında puanlar
     ↓
[Direktör]     Puan sıralamasına göre ödülleri belirler → gösterim programını hazırlar
               → dönemi "tamamlandı" yapar, sonuçlar yayınlanır
     ↓
[İzleyici]     Programı ve sonuçları görür, filmleri favorilerine ekler
```

Her durum değişikliğinde ilgili kullanıcılara uygulama içi bildirim gönderilir.

## 6. Kapsam

- E-posta ve şifre ile kayıt, giriş, çıkış, şifre sıfırlama ve oturum yönetimi
- Rol bazlı ana sayfa ve menüler
- Festival, dönem ve kategori yönetimi
- Film ve ekip bilgisi yönetimi
- Başvuru oluşturma, gönderme, geri çekme ve durum takibi
- Ön eleme değerlendirmesi
- Jüri atama ve kriter bazlı puanlama
- Ödül belirleme ve sonuç yayınlama
- Mekan ve gösterim programı yönetimi
- Film arama, filtreleme ve favoriler
- Uygulama içi bildirimler
- Kullanıcı, rol ve yetki yönetimi
- İstatistikler
- Kritik işlemlerin denetim kaydı

## 7. Kapsam dışı

- Bilet satışı ve ödeme işlemleri
- Video dosyası yükleme (film, gizli Vimeo/YouTube bağlantısı olarak alınır)
- Telefon bildirimi (push notification); bildirimler yalnızca uygulama içindedir
- Web ve masaüstü sürümleri
- Çoklu dil desteği (arayüz Türkçedir)

## 8. Kapsam özeti

| Alan | SpotLight'ta karşılığı | İlgili doküman |
|---|---|---|
| Veri modeli | 18 Firestore koleksiyonu | `04-database-design.md` (PDD-003) |
| Ekranlar | 28 ekran | `02-functional-requirements.md` §12 |
| Online backend | Firebase Authentication + Cloud Firestore | `03-technical-architecture.md` |
| Kimlik doğrulama | Kayıt, giriş, çıkış, şifre sıfırlama, oturum | `02-functional-requirements.md` §3 |
| Backend'de yetkilendirme | Firestore Security Rules | `06-authentication-authorization.md` (PDD-007) |
| Çoklu rol | 6 rol, merkezi rol–yetki yapısı | Bu doküman §4 |
| İşlem bazlı yetki (CRUD) | Rol ve kayıt sahibine göre oluşturma/okuma/güncelleme/silme | `06-authentication-authorization.md` |
| Loading / Error / Empty | Tüm veri ekranlarında | `03-technical-architecture.md` §5 |
| Android | Android emülatörü (API 37) üzerinde doğrulanır | `prompts/001-project-setup.md` |
| PDD dokümantasyonu | `docs/`, `docs/modules/` (13 modül) ve `docs/prompts/` (21 prompt) | `prompts/README.md`, `modules/README.md` |
| Test | 98 otomatik test, 67 manuel senaryo, 11 Security Rules senaryosu | `07-test-report.md` |