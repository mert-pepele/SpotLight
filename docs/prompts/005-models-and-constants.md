# PDD-005 — Veri Modelleri, Sabitler ve Yardımcılar

## 1. Prompt kimliği

- Prompt ID: PDD-005
- Prompt sürümü: 1.0.0
- Geliştirme aşaması: Veri katmanı
- Önceki adımlar: PDD-003 (veritabanı tasarımı), PDD-004 (Firebase)

## 2. Amaç

`04-database-design.md` dosyasındaki 18 koleksiyonun Dart model sınıflarını,
rol/yetki/durum sabitlerini ve form doğrulama yardımcılarını oluştur.

## 3. Yapılacaklar

1. Her koleksiyon için `fromMap(id, map)` ve `toMap()` metotlarına sahip bir model yaz.
2. Modelleri modül bazında 7 dosyada topla (`lib/models/*_models.dart`).
3. `createdAt` / `updatedAt` alanlarını `toMap` içine koyma; servisler bunları
   `FieldValue.serverTimestamp()` ile yazacak.
4. Durumları `EditionStatus` ve `SubmissionStatus` enum'ları olarak tanımla.
5. Rol kodlarını `AppRoles`, yetki kodlarını `AppPermissions` sınıflarında tut.
6. Eksik veya hatalı tipteki alanlarda uygulamanın çökmemesi için güvenli okuma
   yardımcıları yaz (`map_utils.dart`).
7. Belirleyici kimlikler için `buildId` metotları yaz (DI-01, DI-03, DI-04, DI-05).
8. İş kurallarının veri katmanındaki kısmını model metotlarıyla yaz:
   `Edition.acceptsSubmissionsAt` (BR-03), `Submission.isEditable` (BR-05),
   `Screening.overlapsWith` (BR-12), `Score.average`.
9. Form doğrulama kurallarını `Validators` sınıfında yaz.
10. Modeller ve doğrulayıcılar için birim testleri yaz.

## 4. Koleksiyon – sınıf eşleştirmesi

| Koleksiyon | Dart sınıfı | Dosya |
|---|---|---|
| users | `AppUser` | user_models.dart |
| roles | `Role` | user_models.dart |
| permissions | `AppPermission` | user_models.dart |
| festivals | `Festival` | festival_models.dart |
| editions | `Edition` | festival_models.dart |
| categories | `FilmCategory` | festival_models.dart |
| films | `Film` | film_models.dart |
| crew_members | `CrewMember` | film_models.dart |
| submissions | `Submission` | submission_models.dart |
| screening_reviews | `ScreeningReview` | submission_models.dart |
| jury_assignments | `JuryAssignment` | jury_models.dart |
| scores | `Score` | jury_models.dart |
| awards | `Award` | jury_models.dart |
| venues | `Venue` | program_models.dart |
| screenings | `Screening` | program_models.dart |
| favorites | `Favorite` | program_models.dart |
| notifications | `AppNotification` | system_models.dart |
| audit_logs | `AuditLog` | system_models.dart |

İsim kararı: `User` (firebase_auth), `Category` ve `Notification` (Flutter) ile
çakışmamak için `AppUser`, `FilmCategory`, `AppNotification`, `AppPermission` kullanıldı.

## 5. Kabul kriterleri

- 18 koleksiyonun tamamı için model sınıfı bulunur.
- `flutter analyze` hatasız tamamlanır.
- Model ve doğrulayıcı testleri geçer.

## 6. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 19 test geçti
- Commit: `PDD-005 - Veri modelleri, sabitler ve yardımcılar`