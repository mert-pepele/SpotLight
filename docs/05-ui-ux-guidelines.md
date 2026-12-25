# 05 — Arayüz ve Kullanıcı Deneyimi Rehberi

## 1. Görsel dil

- Tasarım sistemi: Material 3.
- Ana renk: amber `#E0A100` (`AppTheme.seedColor`); diğer renkler bundan üretilir.
- Açık ve koyu tema desteklenir; kullanıcı Ayarlar ekranından seçer, seçim
  `users.darkMode` alanında saklanır ve her girişte uygulanır.
- Simgeler Material "outlined" ailesindendir.

## 2. Gezinme

- Giriş sonrası ana ekran **Ana Sayfa (S04)**'dır.
- **Yan menü (Drawer):** "Genel", "Yönetim", "Hesap" grupları. Kullanıcı yalnızca rolünün
  yetkisi olan menüleri görür.
- **Hızlı erişim kartları:** Ana sayfada, menüdeki Genel ve Yönetim ekranlarının kartları.
- Ekranlar arası geçiş `Navigator.push` ile yapılır; geri tuşu bir önceki ekrana döner.
- Çıkış yapınca tüm ekran geçmişi temizlenir ve giriş ekranı açılır.
- Henüz geliştirilmemiş ekranlar "Bu ekran PDD-0xx adımında geliştirilecek" sayfasını açar.

## 3. Ekran düzeni

| Kural | Değer |
|---|---|
| Kenar boşluğu | Liste ekranları 16 px, form ekranları 24 px |
| Geniş ekranlarda içerik genişliği | En fazla 600 px, ortalı (giriş/kayıt 420 px) |
| Başlık | Her ekranda `AppBar` başlığı |
| Ekleme işlemi | Liste ekranlarında sağ altta `FloatingActionButton` |
| Satır işlemleri | Liste elemanında `PopupMenuButton` (Düzenle / Sil) |
| Kaydırma | Formlar `SingleChildScrollView`, listeler `ListView` |

## 4. Rol bazlı menü

| Menü | Gerekli yetki | Admin | Direktör | Ön Eleme | Jüri | Yapımcı | İzleyici |
|---|---|:-:|:-:|:-:|:-:|:-:|:-:|
| Festival Dönemleri | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Gösterim Programı | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Keşfet | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Favorilerim | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Filmlerim | `film.own` | | | | | ✅ | |
| Başvurularım | `submission.own` | | | | | ✅ | |
| Ön Eleme Kuyruğu | `submission.review` | ✅ | ✅ | ✅ | | | |
| Jüri Değerlendirme | `score.submit` | | | | ✅ | | |
| Jüri Atama | `jury.assign` | ✅ | ✅ | | | | |
| Ödül Yönetimi | `award.manage` | ✅ | ✅ | | | | |
| Mekan Yönetimi | `venue.manage` | ✅ | ✅ | | | | |
| İstatistikler | `stats.view` | ✅ | ✅ | | | | |
| Kullanıcı Yönetimi | `user.manage` | ✅ | | | | | |
| Rol ve Yetki Yönetimi | `role.manage` | ✅ | | | | | |
| Bildirimler, Profil, Ayarlar | — | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

Menü tanımları `lib/screens/home/app_menu.dart` dosyasındadır.

## 5. Formlar

- Zorunlu alanlar boş bırakıldığında alanın altında Türkçe hata mesajı gösterilir (`Validators`).
- Kaydet butonu işlem sırasında devre dışı kalır ve yükleniyor göstergesi gösterir.
- Başarılı işlem sonrası `SnackBar` ile bilgi verilir.

## 6. Durumlar ve geri bildirim

| Durum | Bileşen |
|---|---|
| Yükleniyor | `LoadingView` |
| Hata | `ErrorView` (mesaj + "Tekrar dene") |
| Boş liste | `EmptyView` (simge + açıklama + varsa aksiyon butonu) |
| İşlem sonucu | `SnackBar` |
| Silme | Onay diyaloğu ("... silinsin mi?") |

Ortak bileşenler `lib/widgets/state_views.dart` dosyasındadır.

## 7. Erişilebilirlik

- Simge butonlarının hepsinde `tooltip` bulunur.
- Metinler Türkçedir; kısaltma kullanılmaz.
- Uzun başlıklar `maxLines` ve `ellipsis` ile taşmadan gösterilir.