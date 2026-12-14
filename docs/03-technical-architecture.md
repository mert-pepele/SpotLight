# 03 — Teknik Mimari ve Kodlama Standartları

## 1. Teknoloji yığını

| Alan | Teknoloji | Not |
|---|---|---|
| Mobil uygulama | Flutter 3.47.8, Dart 3.13.7 | Hedef: Android |
| Kimlik doğrulama | Firebase Authentication | E-posta / şifre |
| Veritabanı | Cloud Firestore | Koleksiyon / doküman yapısı |
| Backend yetkilendirme | Firestore Security Rules | Rol ve işlem bazlı |
| Durum yönetimi | provider | |
| Yönlendirme | go_router | Oturum ve role göre yönlendirme |

Paketler ilgili PDD adımında eklenir; bu doküman o adımda güncellenir.

## 2. Katmanlar ve sorumlulukları

```
Ekran (screens)  →  Provider  →  Repository  →  Service  →  Firebase
      ↑                                                        │
      └──────────── durum (loading / data / empty / error) ────┘
```

| Klasör | Sorumluluk | Yapamaz |
|---|---|---|
| `screens/` | Arayüzü çizer, kullanıcı etkileşimini provider'a iletir | Firebase'e erişemez |
| `widgets/` | Birden fazla ekranda kullanılan ortak bileşenler | İş kuralı içeremez |
| `providers/` | Ekran durumunu tutar, repository'yi çağırır | Firebase'e doğrudan erişemez |
| `repositories/` | İş kuralları, veri dönüştürme, model üretme | Arayüz kodu içeremez |
| `services/` | Firebase ile ham iletişim (Auth, Firestore) | İş kuralı içeremez |
| `models/` | Veri sınıfları, `fromMap` / `toMap` | Başka katmanı çağıramaz |
| `core/constants/` | Koleksiyon adları, roller, sabitler | |
| `core/theme/` | Renkler, yazı stilleri, tema | |
| `core/routes/` | Rota tanımları ve yetki yönlendirmeleri | |
| `core/errors/` | Uygulama hata sınıfları ve Türkçe hata mesajları | |
| `core/utils/` | Validasyon, tarih biçimlendirme gibi yardımcılar | |

## 3. Klasör yapısı

```
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── routes/
│   ├── theme/
│   └── utils/
├── models/
├── services/
├── repositories/
├── providers/
├── screens/        (modül bazlı alt klasörler: auth/, festival/, submission/ ...)
├── widgets/
└── main.dart
```

## 4. Kodlama standartları

- Dosya adları `snake_case`: `festival_repository.dart`
- Sınıf adları `PascalCase`: `FestivalRepository`
- Değişken ve metot adları `camelCase`: `fetchFestivals()`
- Ekran sınıfları `Screen`, provider sınıfları `Provider` ekiyle biter.
- Firestore koleksiyon adları kodda yazılmaz; `core/constants` içindeki sabitlerden okunur.
- Kullanıcıya görünen metinler Türkçedir.
- `flutter analyze` uyarı vermeyecek şekilde kod yazılır.

## 5. Ekran durumları

Veri gösteren her ekran şu dört durumu ele alır:

| Durum | Gösterilen |
|---|---|
| loading | Yükleniyor göstergesi |
| success | Veri |
| empty | Açıklayıcı boş durum mesajı ve varsa ilgili aksiyon butonu |
| error | Türkçe hata mesajı ve "Tekrar dene" butonu |

## 6. Responsive tasarım

- Sabit piksel genişlikleri yerine `Expanded`, `Flexible` ve `LayoutBuilder` kullanılır.
- Geniş ekranlarda içerik en fazla 600 px genişliğe sınırlanır ve ortalanır.
- Listeler küçük ekranda kaydırılabilir olur, taşma (overflow) hatası verilmez.

## 7. Güvenlik ilkesi

Arayüzdeki yetki kontrolleri yalnızca kullanıcı deneyimi içindir.
Asıl yetki kontrolü Firestore Security Rules içinde yapılır.
Kural ve rol tanımları `docs/06-authentication-authorization.md` dosyasında yer alır.