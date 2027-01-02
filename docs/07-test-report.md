# 07 — Test Raporu

Tarih: 02.01.2027 · Prompt: `prompts/020-tests-and-authorization.md`

## 1. Kapsam ve yöntem

Uygulama üç seviyede test edilmiştir:

| Seviye | Araç | Ne doğrulanır |
|---|---|---|
| Otomatik (birim ve widget) | `flutter test` | İş kuralları, doğrulamalar, hesaplamalar, form davranışı, rol–menü matrisi |
| Manuel (uçtan uca) | Android emülatörü (API 37), 6 farklı roldeki test hesabı | Ekran akışları, Firestore kayıtları, bildirimler, denetim kayıtları |
| Backend yetkilendirme | Firebase Console — Rules Playground | Yetkisiz isteklerin sunucuda reddedilmesi |

Her modülün test senaryoları kendi prompt dosyasının "Test senaryoları" bölümündedir;
bu rapor sonuçları tek yerde toplar. `flutter analyze` sonucu: **No issues found**.

## 2. Otomatik testler

| Dosya | Tür | Test | Kapsam | Prompt |
|---|---|:-:|---|---|
| `test/widget_test.dart` | Widget | 4 | Giriş ve kayıt formları, kayıtta seçilebilen roller | PDD-006 |
| `test/models_test.dart` | Birim | 12 | Model dönüşümleri, durum geçişleri | PDD-005 |
| `test/validators_test.dart` | Birim | 5 | Form doğrulamaları | PDD-005 |
| `test/seed_data_test.dart` | Birim | 4 | Varsayılan rol–yetki matrisi | PDD-007 |
| `test/menu_test.dart` | Birim | 4 | Role göre menü | PDD-008 |
| `test/festival_test.dart` | Birim + Widget | 5 | Dönem tarihleri, durum etiketi, onay diyaloğu | PDD-009 |
| `test/film_test.dart` | Widget | 3 | Film formu, poster yer tutucusu | PDD-010 |
| `test/submission_test.dart` | Birim + Widget | 10 | Kategori süresi, gönderme ve geri çekme kuralları | PDD-011 |
| `test/screening_test.dart` | Birim | 6 | Ön eleme kararı kuralları | PDD-012 |
| `test/jury_test.dart` | Birim | 3 | Jüri atama kuralları | PDD-013 |
| `test/score_test.dart` | Birim + Widget | 4 | Puan doğrulama, puan kaydırıcısı | PDD-014 |
| `test/award_test.dart` | Birim | 6 | Sıralama, kazanan seçimi, ödül kilidi | PDD-015 |
| `test/program_test.dart` | Birim | 6 | Gösterim çakışması ve planlama kuralları | PDD-016 |
| `test/discover_test.dart` | Birim | 6 | Katalog, Türkçe arama, filtreler | PDD-017 |
| `test/user_test.dart` | Birim | 5 | Rol değişikliği (BR-13), kullanıcı arama | PDD-018 |
| `test/role_stats_test.dart` | Birim | 7 | Yetki matrisi düzenleme, istatistik hesapları | PDD-019 |
| `test/authorization_matrix_test.dart` | Birim | 8 | 6 rolün ekran erişimi, menü–yetki tutarlılığı | PDD-020 |
| **Toplam** | | **98** | 87 birim, 11 widget | |

Sonuç: `flutter test` → **98 test geçti**.

## 3. Manuel testler

| Modül | Prompt | Senaryo | Geçti | Bekliyor |
|---|---|:-:|:-:|:-:|
| AUTH — Kayıt, giriş, oturum | PDD-006 | 5 | 5 | 0 |
| HOME — Ana sayfa, profil, ayarlar | PDD-008 | 4 | 3 | 0 ¹ |
| FEST — Festival, dönem, kategori | PDD-009 | 5 | 5 | 0 |
| FILM — Filmler ve ekip | PDD-010 | 5 | 5 | 0 |
| SUB — Başvurular | PDD-011 | 5 | 5 | 0 |
| SCR — Ön eleme | PDD-012 | 7 | 7 | 0 |
| JURY — Jüri atama | PDD-013 | 5 | 5 | 0 |
| SCORE — Jüri puanlama | PDD-014 | 4 | 4 | 0 |
| AWD — Ödüller ve sonuçlar | PDD-015 | 5 | 5 | 0 |
| PROG — Mekanlar ve program | PDD-016 | 6 | 6 | 0 |
| DISC — Keşfet ve favoriler | PDD-017 | 4 | 4 | 0 |
| USER, NOTIF — Kullanıcılar, bildirimler | PDD-018 | 6 | 6 | 0 |
| ROLE, STAT — Roller, istatistikler | PDD-019 | 6 | 6 | 0 |
| **Toplam** | | **67** | **66** | **0** |

¹ T-HOME-08 uygulanamaz: PDD-019 ile menüdeki tüm ekranlar tamamlandığı için "geliştirilecek" sayfası artık hiçbir menüden açılmaz (T-RBAC-07 bunu otomatik doğrular).

Manuel testler 02.01.2027'de, 6 rolün her biri için bir test hesabıyla uçtan uca bir festival senaryosu olarak çalıştırılmıştır. "SpotLight 2027" dönemi taslaktan tamamlandıya kadar tüm durumlardan geçirilmiştir.
Seçkiye kalan ve ödül alan, reddedilen (notlu) ve geri çekilen birer başvuru; iki salon ve
gösterim programı oluşturulmuştur.

## 4. Security Rules testleri

Bu testler, arayüz atlanıp doğrudan Firestore'a istek atıldığında yetkilendirmenin
**sunucuda** uygulandığını gösterir.

**Yöntem:** Firebase Console → Firestore Database → Rules → Rules Playground.
Simülasyon türü, doküman yolu ve "Authenticated" seçeneğiyle kullanıcının UID'si girilir
(UID'ler Authentication sayfasından kopyalanır). Simülatör, kuraldaki `get()` çağrıları için
gerçek veritabanındaki `users` ve `roles` dokümanlarını okur.

| No | Senaryo | İstek | Kullanıcı | Beklenen | Kural | Sonuç |
|---|---|---|---|---|---|---|
| T-AUTHZ-02 | Başka kullanıcının profilini okuma | get `/users/{adminUid}` | İzleyici | Reddedilir | users read | ✅ |
| T-AUTHZ-03 | Kayıtta kendine admin rolü verme (BR-01) | create `/users/test-uid` + `role: "admin"` | test-uid | Reddedilir | users create | ✅ |
| T-AUTHZ-04 | Giriş yapmadan rolleri okuma | get `/roles/viewer` | Giriş yok | İzin verilir | roles read | ✅ |
| T-AUTHZ-05 | Reddedilmiş başvuruyu okuma | get `/submissions/{Kırık Ayna başvurusu}` | İzleyici | Reddedilir | submissions read | ✅ |
| T-AUTHZ-07 | Oturum açıkken yetkisi kaldırılan direktörün mekan kaydetmesi | Uygulamadan mekan ekleme | Direktör | Reddedilir | venues write, `can()` | ✅ |
| T-AUTHZ-08 | Jüri puanını yetkisiz okuma (BR-10) | get `/scores/{herhangi bir puan}` | Yapımcı | Reddedilir | scores read | ✅ |
| T-AUTHZ-09 | Başkasının filmini değiştirme (BR-06) | update `/films/{Son Kare}` + `title` | İzleyici | Reddedilir | films update | ✅ |
| T-AUTHZ-10a | Yetkisiz mekan oluşturma | create `/venues/test` | İzleyici | Reddedilir | venues write | ✅ |
| T-AUTHZ-10b | Yetkili mekan oluşturma | create `/venues/test` | Direktör | İzin verilir | venues write | ✅ |
| T-AUTHZ-11 | Admin'in kendi rolünü değiştirmesi (BR-13) | update `/users/{adminUid}` + `role: "viewer"` | Admin | Reddedilir | users update | ✅ |
| T-AUTHZ-12 | Denetim kaydını silme | delete `/audit_logs/{herhangi bir kayıt}` | Admin | Reddedilir | audit_logs delete | ✅ |

T-AUTHZ-01 (rollerin ve yetkilerin yüklenmesi) PDD-007'de ✅. T-AUTHZ-07, PDD-019'daki T-ROLE-07 ile aynı senaryodur.

## 5. İş kuralı izlenebilirliği

| Kural | Açıklama (kısa) | Backend | Otomatik test | Manuel / Rules test |
|---|---|---|---|---|
| BR-01 | Kayıtta yalnızca İzleyici / Yapımcı | users create | T-AUTH-04 | T-AUTH-05, T-AUTHZ-03 |
| BR-02 | Pasif kullanıcı veriye erişemez | `isActive()` | — | T-USER-09 |
| BR-03 | Başvuru yalnızca açık dönemde, süre içinde | submissions create/update | T-SUB-03–06 | T-SUB-12, T-SCR-13 |
| BR-04 | Bir film bir döneme bir kez başvurur | Kimlik `{filmId}_{editionId}` | — | T-SUB-13 |
| BR-05 | Yalnızca taslak düzenlenir / silinir | submissions update/delete | T-SUB-03–06 | T-SUB-11, T-SUB-15 |
| BR-06 | Yapımcı yalnızca kendi verisini yönetir | films, submissions `ownerId` | — | T-FILM-04–08, T-AUTHZ-09 |
| BR-07 | Karar yalnızca gönderilmiş başvuruya; retde not zorunlu | submissions, screening_reviews | T-SCR-01–06 | T-SCR-08, T-SCR-09 |
| BR-08 | Jüri yalnızca atandığı kategoriyi puanlar | scores create (`jury_assignments` kontrolü) | T-JURY-01 | T-SCORE-07 |
| BR-09 | Tek puan kaydı, yalnızca `judging` aşamasında | Kimlik `{submissionId}_{juryId}`, scores | T-SCORE-01–03 | T-SCORE-05, T-SCORE-06 |
| BR-10 | Jüri diğer puanları göremez | scores read | — | T-SCORE-08, T-AUTHZ-08 |
| BR-11 | Ödül yalnızca seçki başvurusuna | awards write (`award.manage`) + servis | T-AWD-02–05 | T-AWD-08 |
| BR-12 | Programda yalnızca seçki filmleri, çakışma yok | screenings write + servis | T-PROG-01–05 | T-PROG-08, T-PROG-09 |
| BR-13 | Admin kendi rolünü / aktifliğini değiştiremez | users update `!isOwner` | T-USER-01 | T-USER-07, T-AUTHZ-11 |
| BR-14 | Taslak dönemleri yalnızca yöneticiler görür | editions read | — | T-FEST-08 |
| BR-15 | Video yüklenmez, yalnızca bağlantı | Storage kullanılmaz | T-FILM-02 | T-FILM-04 |

Veri bütünlüğü kuralları (DI-01 – DI-11) ve karşılık gelen testler: `docs/04-database-design.md` ve ilgili prompt dosyaları.

## 6. Rol bazlı erişim özeti

- **Ekran erişimi:** 6 rolün her biri için görünen menüler `authorization_matrix_test.dart` ile
  docs/06 §2 matrisine karşı otomatik doğrulanır (T-RBAC-01 – 06). Menüdeki her ekranın
  yazıldığı (T-RBAC-07) ve her yetki kodunun tanımlı olduğu (T-RBAC-08) ayrıca test edilir.
- **İşlem (CRUD) erişimi:** Koleksiyon bazında kurallar docs/06 §3'tedir; §4'teki Rules
  Playground senaryoları hem reddedilen hem izin verilen istekleri kapsar.
- **Merkezi yönetim:** Yetki değişikliğinin menüye ve backend'e etkisi T-ROLE-06 ve T-ROLE-07 ile doğrulanır.

## 7. Bilinen sınırlamalar

- Security Rules için otomatik test (Firebase Emulator Suite) kurulmamıştır; kurallar Rules Playground ile elle test edilmiştir.
- Uçtan uca akışlar otomatik (integration test) değil, emülatörde elle test edilmiştir.
- Firestore alan bazında okuma kısıtı desteklemediği için seçkideki filmlerin `videoUrl` alanı
  teknik olarak aktif kullanıcılara okunurdur; arayüz bu alanı yalnızca yetkili rollere gösterir (docs/06 §4).
- Yalnızca Android'de test edilmiştir.
- NFR-05 (en fazla 20 kayıtlık sayfalı yükleme) yalnızca denetim kayıtlarında uygulanmıştır; diğer
  listeler festival ölçeğinde küçük olduğundan tek sorguyla yüklenir.

## 8. Testleri çalıştırma

```bash
flutter pub get
flutter analyze
flutter test
```