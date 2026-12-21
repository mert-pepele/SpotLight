# PDD-004 — Firebase Kurulumu ve Bağlantı Doğrulaması

## 1. Prompt kimliği

- Prompt ID: PDD-004
- Prompt sürümü: 1.0.0
- Geliştirme aşaması: Backend (Firebase) bağlantısı
- Önceki adımlar: PDD-001 v1.1, PDD-002, PDD-003

## 2. Amaç

Flutter uygulamasını Firebase projesine bağla, Authentication ve Firestore servislerini
etkinleştir, başlangıç güvenlik kurallarını backend'e yükle ve bağlantıyı uygulama
içinden doğrula.

## 3. Yapılacaklar

1. Firebase Console'da `spotlight-festival` projesini oluştur.
2. Authentication'da E-posta/Şifre giriş yöntemini etkinleştir.
3. Firestore'u production mode ile `europe-west3` konumunda oluştur.
4. `flutterfire configure --platforms=android` ile `firebase_options.dart` ve
   `google-services.json` dosyalarını üret.
5. `firebase_core`, `firebase_auth`, `cloud_firestore`, `intl` paketlerini ekle.
6. `firebase init firestore` ile `firestore.rules` ve `firestore.indexes.json` oluştur.
7. Başlangıç kurallarını yaz: `roles` herkese okunur, diğer her şey kapalı. Kuralları deploy et.
8. `Collections` sabit sınıfını oluştur (18 koleksiyon adı).
9. `HealthService` ile `roles` okumasını ve `users` okumasının reddedildiğini sunucudan doğrula.
10. Sonucu gösteren geçici `FirebaseCheckScreen` ekranını yaz; yükleniyor ve hata durumlarını ele al.
11. Widget testinde sahte servis kullan; testler gerçek Firebase'e bağlanmasın.

## 4. Kısıtlar

- Firestore test mode kullanılmayacak (veritabanını herkese açık bırakır).
- Firebase API anahtarı gizli bilgi değildir; erişim Security Rules ile korunur.
  Bu nedenle `firebase_options.dart` ve `google-services.json` repoya eklenir.
- Yalnızca Android platformu yapılandırılır.

## 5. Kabul kriterleri

- `flutter analyze` hatasız tamamlanır, `flutter test` geçer.
- Emülatörde "Firebase bağlantısı başarılı" ve "Güvenlik kuralları aktif" mesajları görünür.
- `firebase deploy --only firestore:rules` başarılı olur.

## 6. Sonuç

- Durum: Tamamlandı
- Firebase proje ID: 'spotlight-festival-fc079'
- Firestore konumu: europe-west3
- `flutter analyze`: No issues found
- `flutter test`: 2/2 test geçti
- Emülatör: "Firebase bağlantısı başarılı", "roles koleksiyonunda 0 kayıt var", "Güvenlik kuralları aktif"
- Commit: `PDD-004 - Firebase kurulumu ve bağlantı doğrulaması`