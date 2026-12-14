# PDD-001 — SpotLight Proje Kurulumu ve Mimari Standartlar

## 1. Prompt kimliği

- Prompt ID: PDD-001
- Prompt sürümü: 1.0.0
- Proje adı: SpotLight – Kısa Film Festivali Yönetim Uygulaması
- Geliştirme aşaması: Proje kurulumu ve mimari standartlar
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)
- Hedef platform: Android (iOS dosyaları korunur, zorunlu değildir)

## 2. Projenin amacı

SpotLight; kısa film yapımcılarının festivallere başvurabildiği, ön eleme ekibinin
başvuruları süzdüğü, jürinin filmleri değerlendirip puanladığı ve izleyicilerin
gösterim programını takip edebildiği çok rollü bir mobil festival yönetim uygulamasıdır.

Bu promptun amacı işlevsel modül geliştirmek DEĞİLDİR. Yalnızca projenin
sürdürülebilir ve katmanlı bir yapıyla başlamasını sağlayacak klasörleri,
mimari standartları ve PDD doküman düzenini oluşturmaktır.

## 3. Teknoloji kararları

- Geliştirme ortamı: macOS 15.6.1 (Apple Silicon)
- Flutter: 3.47.8 stable
- Dart: 3.13.7
- Android SDK: 36.0.0
- Backend: Firebase (Authentication, Cloud Firestore, Security Rules) — PDD-004'te bağlanacak
- Durum yönetimi: provider
- Yönlendirme: go_router
- Flutter proje adı: `spotlight`
- Organization: `com.spotlight`
- Android application ID: `com.spotlight.spotlight`

## 4. Yapılacaklar

1. Mevcut Git deposunun içine `flutter create` ile Android ve iOS platformlu proje oluştur.
2. `lib/` altında şu katman klasörlerini oluştur: `core/constants`, `core/theme`,
   `core/routes`, `core/utils`, `core/errors`, `models`, `services`, `repositories`,
   `providers`, `screens`, `widgets`.
3. `docs/`, `docs/modules/` ve `docs/prompts/` klasörlerini oluştur.
4. Boş klasörlere `.gitkeep` ekle.
5. Kök dizine yapay zekâ geliştirme kurallarını içeren `AGENTS.md` dosyasını ekle.
6. `docs/03-technical-architecture.md` dosyasında katman sorumluluklarını,
   veri akışını ve kodlama standartlarını tanımla.
7. `docs/prompts/README.md` dosyasında prompt arşivi tablosunu başlat.
8. `README.md` dosyasını proje tanıtımı ve dokümantasyon bağlantılarıyla güncelle.
9. Varsayılan sayaç uygulamasını kaldır; yerine yalnızca "SpotLight" başlığını gösteren
   bir yer tutucu ekran koy ve widget testini buna göre güncelle.

## 5. Kısıtlar

- Firebase veya başka bir paket bu aşamada EKLENMEYECEK.
- Ekran, servis veya model sınıfı yazılmayacak.
- Flutter tarafından üretilen platform dosyaları değiştirilmeyecek.
- Flutter sürümü proje boyunca yükseltilmeyecek.

## 6. Kabul kriterleri

- `flutter analyze` hatasız tamamlanır.
- `flutter test` başarılı olur.
- Uygulama Android emülatöründe açılır ve "SpotLight" yazısını gösterir.
- Tüm klasörler GitHub'da görünür.

## 7. Sonuç

- Durum: Tamamlandı
- Commit: `PDD-001 - Proje kurulumu, klasör yapısı ve mimari standartlar`