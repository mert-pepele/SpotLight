# PDD-009 — Festival, Dönem ve Kategori Yönetimi

## 1. Prompt kimliği

- Prompt ID: PDD-009
- Prompt sürümü: 1.0.0
- Modül: FEST
- Ekranlar: S08 Festival Dönemleri, S09 Dönem Detayı, S10 Dönem Formu
- Önceki adımlar: PDD-007 (yetkiler), PDD-008 (menü ve ortak bileşenler)

## 2. Amaç ve kapsam

Festivallerin, yıllık dönemlerin ve yarışma kategorilerinin oluşturulmasını, listelenmesini,
güncellenmesini ve silinmesini; dönem durumunun ileri taşınmasını sağla.

## 3. Veri

- `festivals`, `editions`, `categories` (bkz. `04-database-design.md` §2.4–2.6)
- `audit_logs`: dönem durum değişiklikleri (`edition_status_changed`)
- `submissions`: silme öncesi bütünlük kontrolü (DI-07)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S08 | Dönem kartları (başlık, festival, tarih, durum etiketi). Durum filtre çipleri. `edition.manage` için "Yeni dönem" butonu; `festival.manage` için festival paneli (liste, ekleme, düzenleme). Yükleniyor / hata / boş durumları. |
| S09 | Festival, durum, başvuru ve festival tarihleri, kategoriler. Başvuru açıksa yapımcıya bilgi kartı. Yöneticiye düzenleme, onaylı durum ilerletme ve taslak dönem silme. |
| S10 | Festival seçimi, yıl, başlık, dört tarih. Yeni dönem kaydedildikten sonra kategori bölümü açılır; kategori ekleme, düzenleme, silme diyaloglarla yapılır. |

## 5. İş kuralları

- BR-14: Yönetici olmayanlar taslak dönemleri görmez; sorgu `status != draft` filtresiyle yapılır.
- FR-FEST-03: Durum yalnızca ileri taşınır, geri alınamaz; her geçiş denetim kaydına yazılır.
- FR-FEST-04: Yalnızca taslak ve başvurusu olmayan dönem silinir; kategorileri de silinir.
- DI-07: Başvurusu olan kategori silinemez.
- Tarih kuralları: başvuru başlangıcı < başvuru bitişi ≤ festival başlangıcı ≤ festival bitişi.
- Kategori süresi 1–60 dakika arasındadır.

## 6. Backend ve güvenlik

- `festivals` yazma: `festival.manage` (Admin).
- `editions`, `categories` yazma: `edition.manage` (Admin, Direktör).
- `editions` taslak okuma ve silme: `edition.manage`.
- `audit_logs` oluşturma: kullanıcı yalnızca kendi adına.

## 7. Dosyalar

- `lib/services/festival_service.dart`, `lib/services/audit_service.dart`
- `lib/screens/festival/edition_list_screen.dart`, `edition_detail_screen.dart`,
  `edition_form_screen.dart`, `festival_manager_sheet.dart`
- `lib/widgets/status_chip.dart`, `confirm_dialog.dart`, `festival_dialogs.dart`
- `lib/models/festival_models.dart` (`Edition.copyWith` eklendi)

## 8. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-FEST-01 | Tutarlı dönem tarihleri kabul edilir | Birim testi | ✅ |
| T-FEST-02 | Başvuru bitişi başlangıçtan önce olamaz | Birim testi | ✅ |
| T-FEST-03 | Başvurular festivalden önce kapanmalı | Birim testi | ✅ |
| T-FEST-04 | Durum etiketi Türkçe gösterilir | Widget testi | ✅ |
| T-FEST-05 | Onay diyaloğu onaylanınca true döner | Widget testi | ✅ |
| T-FEST-06 | Admin festival oluşturur | Manuel | |
| T-FEST-07 | Admin dönem ve 3 kategori oluşturur | Manuel | |
| T-FEST-08 | Yapımcı taslak dönemi görmez, "Yeni dönem" butonunu görmez | Manuel | |
| T-FEST-09 | Dönem "Başvuruya açık" yapılır, `audit_logs` kaydı oluşur | Manuel | |
| T-FEST-10 | Taslak dönem silinir | Manuel | |

## 9. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 34 test geçti
- Commit: `PDD-009 - Festival, dönem ve kategori yönetimi`