# PDD-008 — Rol Bazlı Ana Sayfa, Menü, Profil ve Ayarlar

## 1. Prompt kimliği

- Prompt ID: PDD-008
- Prompt sürümü: 1.0.0
- Modül: USER, gezinme
- Ekranlar: S04 Ana Sayfa, S05 Profil, S06 Ayarlar
- Önceki adımlar: PDD-006 (kimlik doğrulama), PDD-007 (yetkiler)

## 2. Amaç ve kapsam

Kullanıcının rolüne göre değişen ana sayfayı ve yan menüyü, profil düzenlemeyi ve ayarlar
ekranını geliştir. Arayüz kurallarını `docs/05-ui-ux-guidelines.md` dosyasında belgele.

## 3. Yapılacaklar

1. `05-ui-ux-guidelines.md`: renk, gezinme, ekran düzeni, rol bazlı menü tablosu, formlar, durumlar.
2. `AppTheme`: açık/koyu tema; kullanıcı tercihi `SessionService` yüklenirken uygulanır.
3. `LoadingView`, `ErrorView`, `EmptyView` ortak durum bileşenleri.
4. `app_menu.dart`: menü elemanları ve görünürlük kuralı (`permission` → `SessionService.can`).
5. S04: karşılama kartı, rol açıklaması, hızlı erişim kartları, gruplu yan menü, çıkış.
   Admin için roller yüklenmemişse yükleme kartı.
6. S05: ad soyad (zorunlu), şehir, biyografi düzenleme (`UserService.updateProfile`).
7. S06: bildirim tercihi ve koyu tema (anında uygulanır, hata olursa geri alınır),
   şifre değiştirme bağlantısı, hakkında, çıkış.
8. Geliştirilmemiş ekranlar için `ComingSoonScreen`.
9. Menü görünürlüğünü seed verisindeki rollerle test et.
10. Geliştirme planını 3 Ocak 2027 teslim tarihine göre güncelle.

## 4. Backend ve güvenlik

- Profil ve ayar güncellemeleri PDD-007 kuralına tabidir: kullanıcı yalnızca `fullName`, `bio`,
  `city`, `notificationsEnabled`, `darkMode`, `updatedAt` alanlarını değiştirebilir.
- Menü gizleme yalnızca arayüz içindir; her ekranın verisi Security Rules ile korunur.

## 5. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-HOME-01 | Yapımcı Filmlerim ve Başvurularım menülerini görür | Birim testi |✅|
| T-HOME-02 | İzleyici yönetim menülerini görmez | Birim testi |✅|
| T-HOME-03 | Admin kullanıcı ve rol yönetimini görür, puanlamayı görmez | Birim testi |✅|
| T-HOME-04 | Jüri yönetimde yalnızca Jüri Değerlendirme'yi görür | Birim testi |✅|
| T-HOME-05 | Admin girişinde Yönetim grubu menüde görünür | Manuel |✅|
| T-HOME-06 | Profilde ad değiştirilir, Firestore'da güncellenir, ana sayfada yeni ad görünür | Manuel |✅|
| T-HOME-07 | Koyu tema açılır, uygulama kapatılıp açılınca koyu tema korunur | Manuel |✅|
| T-HOME-08 | Geliştirilmemiş bir menü "PDD-0xx adımında geliştirilecek" sayfasını açar | Manuel | Uygulanamaz: PDD-019 ile tüm menü ekranları tamamlandı (T-RBAC-07) |

## 6. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 29 test geçti
- Commit: `PDD-008 - Rol bazlı ana sayfa, menü, profil ve ayarlar`