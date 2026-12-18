# PDD-001 — SpotLight Proje Kurulumu ve Mimari Standartlar

## 1. Prompt kimliği

- Prompt ID: PDD-001
- Prompt sürümü: 1.1.0
- Proje adı: SpotLight – Kısa Film Festivali Yönetim Uygulaması
- Geliştirme aşaması: Proje kurulumu ve mimari standartlar
- Geliştirme yaklaşımı: Prompt Driven Development (PDD)
- Hedef platform: Android (iOS dosyaları korunur, zorunlu değildir)

## 2. Değişiklik geçmişi

| Sürüm | Tarih | Değişiklik |
|---|---|---|
| 1.0.0 | 14.12.2026 | İlk sürüm: provider + go_router, Provider → Repository → Service katmanları |
| 1.1.0 | 18.12.2026 | Mimari sadeleştirildi: StatefulWidget + setState, Ekran → Service → Firebase, Navigator ile yönlendirme. Gerekçe: ders örnek projeleriyle aynı sadelik seviyesi ve 10 günlük geliştirme süresi. `providers/`, `repositories/`, `core/routes/`, `core/errors/` klasörleri kaldırıldı. |

## 3. Projenin amacı

SpotLight; kısa film yapımcılarının festivallere başvurabildiği, ön eleme ekibinin
başvuruları süzdüğü, jürinin filmleri değerlendirip puanladığı ve izleyicilerin
gösterim programını takip edebildiği çok rollü bir mobil festival yönetim uygulamasıdır.

Bu promptun amacı işlevsel modül geliştirmek DEĞİLDİR. Yalnızca projenin
sade ve katmanlı bir yapıyla başlamasını sağlayacak klasörleri,
mimari standartları ve PDD doküman düzenini oluşturmaktır.

## 4. Teknoloji kararları

- Geliştirme ortamı: macOS 15.6.1 (Apple Silicon)
- Flutter: 3.47.8 stable
- Dart: 3.13.7
- Android SDK: 36.0.0
- Backend: Firebase (Authentication, Cloud Firestore, Security Rules) — PDD-004'te bağlanacak
- Durum yönetimi: StatefulWidget + setState (ek paket yok)
- Yönlendirme: Navigator + MaterialPageRoute (ek paket yok)
- Flutter proje adı: `spotlight`
- Organization: `com.spotlight`
- Android application ID: `com.spotlight.spotlight`

## 5. Yapılacaklar

1. Mevcut Git deposunun içine `flutter create` ile Android ve iOS platformlu proje oluştur.
2. `lib/` altında şu klasörleri oluştur: `core/constants`, `core/theme`, `core/utils`,
   `models`, `services`, `screens`, `widgets`.
3. `docs/`, `docs/modules/` ve `docs/prompts/` klasörlerini oluştur.
4. Boş klasörlere `.gitkeep` ekle.
5. Kök dizine yapay zekâ geliştirme kurallarını içeren `AGENTS.md` dosyasını ekle.
6. `docs/03-technical-architecture.md` dosyasında katman sorumluluklarını,
   veri akışını ve kodlama standartlarını tanımla.
7. `docs/prompts/README.md` dosyasında prompt arşivi tablosunu başlat.
8. `README.md` dosyasını proje tanıtımı ve dokümantasyon bağlantılarıyla güncelle.
9. Varsayılan sayaç uygulamasını kaldır; yerine yalnızca "SpotLight" başlığını gösteren
   bir yer tutucu ekran koy ve widget testini buna göre güncelle.

## 6. Kısıtlar

- Firebase veya başka bir paket bu aşamada EKLENMEYECEK.
- Ekran, servis veya model sınıfı yazılmayacak.
- Flutter tarafından üretilen platform dosyaları değiştirilmeyecek.
- Flutter sürümü proje boyunca yükseltilmeyecek.

## 7. Kabul kriterleri

- `flutter analyze` hatasız tamamlanır.
- `flutter test` başarılı olur.
- Uygulama Android emülatöründe açılır ve "SpotLight" yazısını gösterir.
- Tüm klasörler GitHub'da görünür.

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 1/1 test geçti
- Emülatör doğrulaması: Android 17 (API 37), sdk gphone64 arm64 — "SpotLight" ekranı görüntülendi
- Commitler:
  - `PDD-001 - Proje kurulumu, klasör yapısı ve mimari standartlar` (v1.0.0)
  - `PDD-001 v1.1 - Mimari sadeleştirildi, geliştirme planı eklendi` (v1.1.0)