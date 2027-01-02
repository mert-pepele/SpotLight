# PDD-003 — SpotLight Veritabanı Tasarımı

## 1. Prompt kimliği

- Prompt ID: PDD-003
- Prompt sürümü: 1.0.1 (02.01.2027: ifade düzenlemesi)
- Geliştirme aşaması: Veri modeli ve Firestore koleksiyon tasarımı
- Önceki adımlar: PDD-001 v1.1 (mimari), PDD-002 (gereksinimler)

## 2. Amaç

`02-functional-requirements.md` dosyasındaki fonksiyonel gereksinimleri, iş kurallarını
ve ekran envanterini karşılayacak Cloud Firestore veri modelini tasarla ve
`docs/04-database-design.md` dosyasında dokümante et.

## 3. Girdiler

- Hedef: en az 15 koleksiyon, koleksiyonlar arası anlamlı ilişkiler,
  veri bütünlüğü ve CRUD işlemleri.
- Durum değerleri: `02-functional-requirements.md` §2.
- İş kuralları: `02-functional-requirements.md` §11 (BR-01 – BR-15).

## 4. Yapılacaklar

1. Her koleksiyon için amaç, doküman kimliği kuralı ve alanları (ad, tip, zorunluluk) tanımla.
2. Koleksiyonlar arası ilişkileri tablo ve ER diyagramı ile göster.
3. Tekrarsızlık gerektiren kayıtlarda (bir filmin bir döneme tek başvurusu,
   bir jürinin bir başvuruya tek puanı vb.) belirleyici doküman kimliği kullan.
4. Her koleksiyonun hangi ekranlarda kullanıldığını eşleştir.
5. Yetki kodlarının kataloğunu tanımla (`permissions` koleksiyonu).
6. Veri bütünlüğü kurallarını ve planlanan sorguları listele.

## 5. Kısıtlar

- Firestore alt koleksiyonları (subcollection) kullanılmaz; tüm koleksiyonlar üst
  seviyededir. Gerekçe: sorguların ve Security Rules'un sade kalması.
- Bu aşamada kod yazılmaz.
- Rol–yetki dağılımı ve Security Rules PDD-007'de yazılır.

## 6. Kabul kriterleri

- En az 15 koleksiyon tanımlanır.
- Her koleksiyon en az bir ekranda kullanılır.
- Her ilişki, referans alanıyla birlikte belirtilir.
- BR-04 ve BR-09 doküman kimliği ile veritabanı seviyesinde garanti edilir.

## 7. Sonuç

- Durum: Tamamlandı
- Koleksiyon sayısı: 18
- Commit: `PDD-003 - Veritabanı tasarımı ve koleksiyon ilişkileri`