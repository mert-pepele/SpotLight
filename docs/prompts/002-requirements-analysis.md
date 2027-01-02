# PDD-002 — SpotLight Proje Kapsamı ve Fonksiyonel Gereksinimler

## 1. Prompt kimliği

- Prompt ID: PDD-002
- Prompt sürümü: 1.0.1 (02.01.2027: ifade düzenlemesi)
- Proje adı: SpotLight
- Geliştirme aşaması: Gereksinim analizi
- Önceki adım: PDD-001 (proje kurulumu ve mimari standartlar)

## 2. Amaç

SpotLight uygulamasının kapsamını, kullanıcı rollerini, ana iş akışını, fonksiyonel
gereksinimlerini, iş kurallarını ve ekran envanterini dokümante et.

Bu promptun çıktıları sonraki tüm promptların (veritabanı, kimlik doğrulama,
yetkilendirme ve modüller) referansıdır.

## 3. Girdiler

- Teknik hedefler: en az 15 koleksiyon, en az 15 ekran, online backend,
  kimlik doğrulama, backend tarafında yetkilendirme, çoklu rol, Android desteği, PDD.
- Proje fikri: Kısa film festivali başvuru, ön eleme, jüri değerlendirmesi, ödül ve
  gösterim programı yönetimi.
- Roller: Admin, Festival Direktörü, Ön Eleme Görevlisi, Jüri, Yapımcı, İzleyici.
- Teknik kararlar: `docs/03-technical-architecture.md`.

## 4. Yapılacaklar

1. `docs/01-project-overview.md` dosyasını oluştur: amaç, problem, kapsam, roller,
   ana iş akışı, kapsam dışı konular ve kapsam özeti tablosu.
2. `docs/02-functional-requirements.md` dosyasını oluştur: modül bazında numaralı
   fonksiyonel gereksinimler (FR), iş kuralları (BR), durum geçişleri, ekran envanteri
   ve fonksiyonel olmayan gereksinimler (NFR).
3. `README.md` ve `docs/prompts/README.md` dosyalarını güncelle.

## 5. Kısıtlar

- Bu aşamada kod yazılmayacak.
- Veritabanı alanları detaylandırılmayacak (PDD-003'ün konusu).
- Yetki matrisi detaylandırılmayacak (PDD-006'nın konusu); yalnızca rollerin
  sorumlulukları tanımlanacak.
- Bilet satışı, ödeme ve video yükleme kapsam dışıdır.

## 6. Kabul kriterleri

- En az 15 ekran ekran envanterinde numaralı olarak listelenir.
- Her ekranın hangi rollere açık olduğu belirtilir.
- Her iş kuralı benzersiz bir kodla (BR-xx) tanımlanır.
- Başvuru ve festival dönemi için durum geçişleri tanımlanır.

## 7. Sonuç

- Durum: Tamamlandı
- Commit: `PDD-002 - Proje kapsamı ve fonksiyonel gereksinimler`