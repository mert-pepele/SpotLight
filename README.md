# SpotLight 🎬

Kısa film yapımcılarının festivallere başvurabildiği, jürinin filmleri değerlendirip
puanlayabildiği, izleyicilerin ise gösterim programını takip edebildiği bir festival
yönetim uygulaması.

Proje, **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmektedir: her
geliştirme adımı önce dokümante edilir, yapay zekâya verilen promptlar
`docs/prompts/` altında arşivlenir ve kod bu dokümanlar referans alınarak üretilir.

## Teknolojiler

Flutter · Dart · Firebase Authentication · Cloud Firestore · Firestore Security Rules

## Kullanıcı rolleri

| Rol | Açıklama |
|---|---|
| Admin | Sistemin genel yönetimi, kullanıcı ve rol yönetimi |
| Festival Direktörü | Festival, kategori, jüri ve program yönetimi |
| Ön Eleme Görevlisi | Başvuruları inceleyip ön elemeden geçirir |
| Jüri | Kendisine atanan filmleri puanlar |
| Yapımcı | Filmlerini festivallere başvurur |
| İzleyici | Festival programını ve filmleri görüntüler |

## Dokümantasyon

- [Geliştirme planı](docs/00-development-plan.md)
- [Proje genel bakışı](docs/01-project-overview.md)
- [Fonksiyonel gereksinimler](docs/02-functional-requirements.md)
- [Teknik mimari](docs/03-technical-architecture.md)
- [PDD prompt arşivi](docs/prompts/README.md)
- [Yapay zekâ geliştirme kuralları](AGENTS.md)
- [Veritabanı tasarımı](docs/04-database-design.md)
- [Kimlik doğrulama ve yetkilendirme](docs/06-authentication-authorization.md)
- [Arayüz ve kullanıcı deneyimi rehberi](docs/05-ui-ux-guidelines.md)
- [Test raporu](docs/07-test-report.md)

## Çalıştırma

```bash
flutter pub get
flutter run
```