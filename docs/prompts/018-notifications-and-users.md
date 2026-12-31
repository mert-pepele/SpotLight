# PDD-018 — Bildirimler ve Kullanıcı Yönetimi

## 1. Prompt kimliği

- Prompt ID: PDD-018
- Prompt sürümü: 1.0.0
- Modül: NOTIF, USER
- Ekranlar: S07 Bildirimler, S26 Kullanıcı Yönetimi, S04 Ana Sayfa (bildirim rozeti)
- Önceki adımlar: PDD-008 (ana sayfa), PDD-012 (bildirim gönderme)

## 2. Amaç ve kapsam

Kullanıcıların bildirimlerini görmesini, okundu işaretlemesini ve silmesini; Admin'in
kullanıcıları listeleyip aramasını, rollerini değiştirmesini ve hesapları aktif/pasif
yapmasını sağla. Ana sayfada okunmamış bildirim sayısını göster.

## 3. Veri

- `notifications` (okuma, `isRead` güncelleme, silme; rol değişikliğinde oluşturma)
- `users` (tümünü okuma ve `role` / `isActive` güncelleme — yalnızca Admin)
- `audit_logs` (`role_changed`, `user_deactivated`)

## 4. Ekran davranışları

| Ekran | Davranış |
|---|---|
| S07 | Bildirimler en yeni başta; türe göre simge; okunmamışlar kalın ve noktalı. Dokununca okundu olur; "Tümünü okundu yap"; sola kaydırarak silme. Bildirim tercihi kapalıysa bilgi kartı. |
| S04 | Zil ikonunda okunmamış bildirim sayısı rozeti; tercih kapalıysa gösterilmez; ekranlardan dönünce ve aşağı çekince yenilenir. |
| S26 | Ad / e-posta araması (Türkçe uyumlu), rol filtre çipleri, kullanıcı sayısı. Kullanıcıya dokununca rol seçimi ve "Hesap aktif" anahtarı. Kendi kaydı kilitli ("(sen)"). |

## 5. İş kuralları

- BR-02: Pasif kullanıcı hiçbir veriye erişemez; giriş yaptığında uyarı görür.
- BR-13: Admin kendi rolünü değiştiremez ve kendini pasif yapamaz.
- FR-STAT-02: Rol değişikliği ve pasifleştirme denetim kaydına yazılır.
- FR-NOTIF-02: Rolü değişen kullanıcıya bildirim gönderilir; yeni rol bir sonraki girişte geçerli olur.
- `notificationsEnabled` tercihi ana sayfa rozetini kontrol eder; bildirimler kaydedilmeye devam eder.

## 6. Backend ve güvenlik

- `users` güncelleme: Admin yalnızca başkasının `role`, `isActive`, `updatedAt` alanlarını değiştirir.
- `notifications`: alıcı yalnızca `isRead` alanını günceller ve kendi bildirimini siler.

## 7. Test senaryoları

| No | Senaryo | Tür | Sonuç |
|---|---|---|---|
| T-USER-01 | Admin kendi rolünü değiştiremez | Birim testi |✅|
| T-USER-02 | Geçersiz rol reddedilir | Birim testi |✅|
| T-USER-03 | Başka kullanıcının rolü değiştirilebilir | Birim testi |✅|
| T-USER-04 | Ad / e-posta araması | Birim testi |✅|
| T-USER-05 | Rol filtresi | Birim testi |✅|
| T-USER-06 | Admin tüm kullanıcıları görür, arar ve filtreler | Manuel |✅|
| T-USER-07 | Admin kendi kaydını düzenleyemez | Manuel |✅|
| T-USER-08 | İzleyicinin rolü değiştirilir, kullanıcıya bildirim gider, tekrar girişte yeni menü görünür | Manuel |✅|
| T-USER-09 | Pasif yapılan kullanıcı giriş yapınca uyarı alır; aktif yapılınca girebilir | Manuel |✅|
| T-NOTIF-01 | Yapımcı ana sayfada rozet görür, bildirimleri listeler | Manuel |✅|
| T-NOTIF-02 | Bildirim okundu olur, "Tümünü okundu yap" çalışır, kaydırarak silinir | Manuel |✅|

## 8. Sonuç

- Durum: Tamamlandı
- `flutter analyze`: No issues found
- `flutter test`: 83 test geçti
- Commit: `PDD-018 - Bildirimler ve kullanıcı yönetimi`