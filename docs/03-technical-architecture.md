# 03 — Teknik Mimari ve Kodlama Standartları

Sürüm: 1.1.0 (bkz. `prompts/001-project-setup.md` değişiklik geçmişi)

## 1. Teknoloji yığını

| Alan | Teknoloji | Not |
|---|---|---|
| Mobil uygulama | Flutter 3.47.8, Dart 3.13.7 | Hedef: Android |
| Kimlik doğrulama | Firebase Authentication | E-posta / şifre |
| Veritabanı | Cloud Firestore | Koleksiyon / doküman yapısı |
| Backend yetkilendirme | Firestore Security Rules | Rol ve işlem bazlı |
| Durum yönetimi | StatefulWidget + setState | Ek paket yok |
| Yönlendirme | Navigator + MaterialPageRoute | Ek paket yok |

Planlanan paketler (PDD-004'te eklenecek): `firebase_core`, `firebase_auth`,
`cloud_firestore`, `intl`. Bunların dışında paket eklenmez.

## 2. Katmanlar

```
Ekran (screens)  →  Service (services)  →  Firebase
      ↑                    │
      └── model (models) ──┘
```

| Klasör | Sorumluluk | Yapamaz |
|---|---|---|
| `screens/` | Arayüzü çizer; `setState` ile yükleniyor, hata ve veri durumunu tutar; servisi çağırır | Firebase'e doğrudan erişemez |
| `widgets/` | Ortak bileşenler: liste elemanları, diyaloglar, durum görünümleri | Servis çağıramaz |
| `services/` | Firebase ile iletişim ve iş kuralları (ör. başvuru yalnızca taslakken düzenlenir) | Arayüz kodu içeremez |
| `models/` | Veri sınıfları: `fromMap`, `toMap`, `copyWith` | Başka katmanı çağıramaz |
| `core/constants/` | Koleksiyon adları, rol kodları, durum değerleri, yetki kodları | |
| `core/theme/` | Renkler ve tema | |
| `core/utils/` | Validasyon ve tarih biçimlendirme yardımcıları | |

## 3. Klasör yapısı

```
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
├── models/
├── services/
├── screens/        (modül bazlı alt klasörler: auth/, festival/, film/ ...)
├── widgets/
└── main.dart
```

## 4. Oturum ve rol bilgisi

- Giriş yapan kullanıcının bilgileri, rolü ve yetkileri `SessionService` içinde tutulur.
- Ekranlar menü ve butonları göstermek için `SessionService`'e sorar
  (ör. `session.can('edition.manage')`).
- Bu kontrol yalnızca kullanıcı deneyimi içindir. Asıl yetki kontrolü
  Firestore Security Rules içinde yapılır (bkz. `06-authentication-authorization.md`).

## 5. Ekran durum kalıbı

Veri gösteren her ekran aynı kalıbı kullanır:

```dart
bool _isLoading = true;
String? _errorMessage;
List<Edition> _items = [];

Future<void> _load() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });
  try {
    final items = await _service.getEditions();
    if (!mounted) return;
    setState(() => _items = items);
  } on Exception catch (error) {
    if (!mounted) return;
    setState(() => _errorMessage = 'Veriler yüklenemedi: $error');
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}
```

| Durum | Gösterilen |
|---|---|
| Yükleniyor | `CircularProgressIndicator` |
| Hata | Hata mesajı ve "Tekrar dene" butonu |
| Boş | Açıklayıcı mesaj ve varsa ilgili aksiyon butonu |
| Veri | Liste / detay; `RefreshIndicator` ile yenilenebilir |

Ekleme, güncelleme ve silme işlemlerinden sonra sonuç `SnackBar` ile bildirilir.
Silme işlemleri onay diyaloğu ile yapılır.

## 6. Kodlama standartları

- Dosya adları `snake_case`: `edition_service.dart`
- Sınıf adları `PascalCase`: `EditionService`
- Değişken ve metot adları `camelCase`: `getEditions()`
- Ekran sınıfları `Screen` ekiyle biter: `EditionListScreen`
- Firestore koleksiyon adları kodda yazılmaz; `core/constants` içindeki sabitlerden okunur.
- Kullanıcıya görünen metinler Türkçedir.
- `flutter analyze` uyarı vermeyecek şekilde kod yazılır.

## 7. Responsive tasarım

- Sabit piksel genişlikleri yerine `Expanded`, `Flexible` ve `Wrap` kullanılır.
- Geniş ekranlarda içerik en fazla 600 px genişliğe sınırlanır ve ortalanır.
- Formlar ve listeler kaydırılabilir olur; taşma (overflow) hatası verilmez.