# PDD-007 — Rol–Yetki Matrisi ve Firestore Security Rules

## 1. Prompt kimliği

- Prompt ID: PDD-007
- Prompt sürümü: 1.0.0
- Modül: ROLE, tüm koleksiyonlar
- Önceki adımlar: PDD-003 (veritabanı), PDD-006 (kimlik doğrulama)

## 2. Amaç

Altı rolün yetkilerini merkezi olarak tanımla, 18 koleksiyonun tamamı için rol ve işlem
bazlı Security Rules yaz ve rolleri veritabanına yükle.

## 3. Yapılacaklar

1. `docs/06-authentication-authorization.md` dosyasında rol–yetki matrisini, koleksiyon bazında
   CRUD yetkilerini ve tasarım kararlarını belgele.
2. `firestore.rules` dosyasında `isActive()`, `isAdmin()`, `can(yetki)` yardımcılarını yaz;
   `can` fonksiyonu yetkiyi `roles/{rol}.permissions` dizisinden okusun.
3. `02-functional-requirements.md` içindeki iş kurallarını (BR-01 – BR-14) ve
   `04-database-design.md` içindeki bütünlük kurallarını (DI-01 – DI-05, DI-10) kurallara işle.
4. Rol ve yetki verilerini `SeedData` sınıfında tanımla; `SeedService` ile yalnızca admin yüklesin.
5. Geçici ana sayfaya admin için yükleme butonu ve yetki sayısı ekle.
6. Seed verisinin tutarlılığını birim testleriyle doğrula.

## 4. Kısıtlar

- Admin rolü ilk kurulumda Firebase Console'dan elle atanır; uygulamadan atanamaz.
- Firebase Emulator Suite kurulmaz; kural testleri Firebase Console Rules Playground ve
  uygulama üzerinden yapılır.

## 5. Kabul kriterleri

- `firebase deploy --only firestore:rules` başarılıdır.
- Admin ile yükleme sonrası Firestore'da 6 rol ve 17 yetki görünür; ana sayfada "Yetki sayısı: 13" yazar.
- T-AUTHZ-01 – 04 senaryoları beklenen sonucu verir.

## 6. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: TEST_SAYISI test geçti
- Commit: `PDD-007 - Rol–yetki matrisi, Security Rules ve rollerin yüklenmesi`