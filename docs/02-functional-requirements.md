# 02 — Fonksiyonel Gereksinimler

Kodlama: `FR-<MODÜL>-<no>` fonksiyonel gereksinim, `BR-<no>` iş kuralı,
`NFR-<no>` fonksiyonel olmayan gereksinim, `S<no>` ekran.

## 1. Modüller

| Kod | Modül |
|---|---|
| AUTH | Kimlik doğrulama |
| USER | Profil, ayarlar ve kullanıcı yönetimi |
| ROLE | Rol ve yetki yönetimi |
| FEST | Festival, dönem ve kategori |
| FILM | Film ve ekip |
| SUB | Başvuru |
| SCR | Ön eleme |
| JURY | Jüri atama ve puanlama |
| AWD | Ödüller |
| PROG | Mekan ve gösterim programı |
| DISC | Keşfet ve favoriler |
| NOTIF | Bildirimler |
| STAT | İstatistik ve denetim kaydı |

## 2. Durum geçişleri

### 2.1 Festival dönemi (`edition.status`)

```
draft → open → screening → judging → completed
```

| Durum | Anlamı | Geçişi yapan |
|---|---|---|
| `draft` | Taslak, yalnızca Direktör ve Admin görür | — |
| `open` | Başvuruya açık | Direktör |
| `screening` | Başvurular kapandı, ön eleme sürüyor | Direktör |
| `judging` | Jüri değerlendirmesi sürüyor | Direktör |
| `completed` | Sonuçlar ve ödüller yayınlandı | Direktör |

Geçişler yalnızca ileri yönlüdür.

### 2.2 Başvuru (`submission.status`)

```
draft → submitted → shortlisted
                  ↘ rejected
submitted → withdrawn
```

| Durum | Anlamı | Geçişi yapan |
|---|---|---|
| `draft` | Taslak | Yapımcı (oluşturma) |
| `submitted` | Gönderildi | Yapımcı |
| `withdrawn` | Geri çekildi | Yapımcı |
| `shortlisted` | Seçkiye kaldı | Ön Eleme Görevlisi |
| `rejected` | Reddedildi | Ön Eleme Görevlisi |

## 3. Kimlik doğrulama (AUTH)

- **FR-AUTH-01** Kullanıcı ad soyad, e-posta, şifre ve rol (İzleyici / Yapımcı) ile kayıt olur.
- **FR-AUTH-02** Kullanıcı e-posta ve şifre ile giriş yapar.
- **FR-AUTH-03** Kullanıcı çıkış yapar.
- **FR-AUTH-04** Uygulama yeniden açıldığında oturum korunur; oturum yoksa giriş ekranı açılır.
- **FR-AUTH-05** Kullanıcı e-postasına şifre sıfırlama bağlantısı isteyebilir.
- **FR-AUTH-06** Pasif durumdaki kullanıcı giriş yaptığında bilgilendirilir ve oturumu kapatılır.

## 4. Profil, ayarlar ve kullanıcı yönetimi (USER)

- **FR-USER-01** Kullanıcı profilini (ad soyad, biyografi, şehir) görüntüler ve günceller.
- **FR-USER-02** Kullanıcı ayarlarından bildirim tercihini ve tema (açık/koyu) seçimini değiştirir.
- **FR-USER-03** Admin tüm kullanıcıları listeler, ada/e-postaya göre arar ve role göre filtreler.
- **FR-USER-04** Admin bir kullanıcının rolünü değiştirir.
- **FR-USER-05** Admin bir kullanıcıyı pasif veya aktif yapar.

## 5. Rol ve yetki yönetimi (ROLE)

- **FR-ROLE-01** Admin rolleri ve her rolün yetkilerini listeler.
- **FR-ROLE-02** Admin bir rolün yetkilerini açıp kapatır.
- **FR-ROLE-03** Yetkiler merkezi olarak `roles` koleksiyonunda tutulur; hem arayüz menüleri
  hem de Security Rules bu yetkileri kullanır.
- **FR-ROLE-04** Her rolün kaç kullanıcıya atandığı gösterilir.

## 6. Festival, dönem ve kategori (FEST)

- **FR-FEST-01** Admin festival oluşturur, günceller (ad, şehir, açıklama, logo bağlantısı).
- **FR-FEST-02** Direktör bir festivale bağlı dönem oluşturur (yıl, başlık, başvuru başlangıç/bitiş tarihi, festival başlangıç/bitiş tarihi).
- **FR-FEST-03** Direktör dönemi günceller ve durumunu ileri taşır.
- **FR-FEST-04** Direktör taslak durumundaki ve başvurusu olmayan dönemi siler.
- **FR-FEST-05** Direktör döneme kategori ekler, günceller, siler (ör. Kurmaca, Belgesel, Animasyon).
- **FR-FEST-06** Tüm kullanıcılar taslak olmayan dönemleri listeler ve detayını görür.

## 7. Film ve ekip (FILM)

- **FR-FILM-01** Yapımcı film oluşturur (ad, özet, süre, yapım yılı, dil, tür, poster bağlantısı, video bağlantısı).
- **FR-FILM-02** Yapımcı kendi filmlerini listeler, günceller ve siler.
- **FR-FILM-03** Yapımcı filme ekip üyesi ekler, günceller, siler (ad soyad, görev).
- **FR-FILM-04** Seçkiye kalan filmlerin detayı tüm kullanıcılara açıktır.

## 8. Başvuru (SUB)

- **FR-SUB-01** Yapımcı kendi filmi için dönem ve kategori seçerek taslak başvuru oluşturur.
- **FR-SUB-02** Yapımcı taslak başvurusunu günceller veya siler.
- **FR-SUB-03** Yapımcı taslak başvurusunu gönderir.
- **FR-SUB-04** Yapımcı gönderilmiş başvurusunu ön eleme başlamadan geri çeker.
- **FR-SUB-05** Yapımcı başvurularını listeler ve duruma göre filtreler.
- **FR-SUB-06** Başvuru detayında durum geçmişi ve (varsa) ön eleme notu gösterilir.

## 9. Ön eleme ve jüri (SCR, JURY)

- **FR-SCR-01** Ön Eleme Görevlisi `screening` durumundaki dönemlerin gönderilmiş başvurularını listeler, kategoriye göre filtreler.
- **FR-SCR-02** Ön Eleme Görevlisi başvuru için "Seçkiye al" veya "Reddet" kararı verir ve not yazar.
- **FR-JURY-01** Direktör jüri rolündeki kullanıcıları bir dönemin bir kategorisine atar ve atamayı kaldırır.
- **FR-JURY-02** Jüri kendisine atanan kategorilerdeki seçki filmlerini listeler; puanladıkları ve bekleyenler ayrı gösterilir.
- **FR-JURY-03** Jüri bir filmi 5 kriterde (hikâye, yönetmenlik, görüntü, ses, genel etki) 1–10 arası puanlar ve yorum yazar.
- **FR-JURY-04** Jüri verdiği puanı günceller.

## 10. Ödül, program, keşfet, bildirim ve istatistik

- **FR-AWD-01** Direktör dönem için ödül tanımlar (ad, varsa kategori).
- **FR-AWD-02** Direktör kategori bazında puan ortalamalarını sıralı görür ve ödülün kazananını seçer.
- **FR-AWD-03** Dönem `completed` olduğunda ödüller herkese görünür.
- **FR-PROG-01** Direktör mekan ekler, günceller, siler (ad, adres, kapasite).
- **FR-PROG-02** Direktör seçki filmleri için gösterim ekler, günceller, siler (film, mekan, tarih-saat).
- **FR-PROG-03** Tüm kullanıcılar gösterim programını güne ve mekana göre filtreleyerek görür.
- **FR-DISC-01** Kullanıcılar seçki filmlerini ada göre arar; dönem, kategori ve türe göre filtreler.
- **FR-DISC-02** Kullanıcılar filmleri favorilere ekler, çıkarır ve favorilerini listeler.
- **FR-NOTIF-01** Kullanıcı bildirimlerini listeler, okundu olarak işaretler ve siler.
- **FR-NOTIF-02** Şu olaylarda bildirim oluşturulur: başvuru seçkiye kaldı/reddedildi, jüri ataması yapıldı, rol değişti, sonuçlar yayınlandı.
- **FR-STAT-01** Admin ve Direktör istatistik ekranında dönem bazında başvuru sayılarını (durum ve kategoriye göre), jüri puanlama ilerlemesini ve role göre kullanıcı sayılarını görür.
- **FR-STAT-02** Rol değişikliği, kullanıcı pasifleştirme, rol yetkisi değişikliği, ön eleme kararı, dönem durum değişikliği ve ödül kararı denetim kaydına yazılır.

## 11. İş kuralları

| Kod | Kural |
|---|---|
| BR-01 | Kayıtta yalnızca `viewer` veya `filmmaker` rolü seçilebilir; diğer roller Admin tarafından atanır. |
| BR-02 | Pasif kullanıcı hiçbir veriye erişemez. |
| BR-03 | Başvuru yalnızca dönem `open` durumundayken ve başvuru bitiş tarihi geçmemişken gönderilebilir. |
| BR-04 | Bir film aynı dönemde yalnızca bir kez başvuru yapabilir. |
| BR-05 | Yapımcı başvurusunu yalnızca `draft` durumundayken güncelleyebilir veya silebilir. |
| BR-06 | Yapımcı yalnızca kendi filmlerini ve başvurularını görebilir ve yönetebilir. |
| BR-07 | Ön eleme kararı yalnızca `submitted` durumundaki başvurulara verilir; reddetme kararında not zorunludur. |
| BR-08 | Jüri yalnızca atandığı dönem ve kategorideki `shortlisted` başvuruları görür ve puanlar. |
| BR-09 | Her jüri üyesi bir başvuruya yalnızca bir puan kaydı oluşturur; puanlar yalnızca dönem `judging` durumundayken oluşturulur ve güncellenir. |
| BR-10 | Jüri üyeleri birbirlerinin puanlarını göremez; tüm puanları Direktör ve Admin görür. |
| BR-11 | Ödül yalnızca ilgili dönemin `shortlisted` başvurusuna verilebilir. |
| BR-12 | Gösterim programına yalnızca `shortlisted` filmler eklenir; aynı mekanda zamanı çakışan iki gösterim olamaz. |
| BR-13 | Admin kendi rolünü değiştiremez ve kendini pasif yapamaz. |
| BR-14 | Taslak dönemler yalnızca Direktör ve Admin tarafından görülür. |
| BR-15 | Video yüklenmez; filmler yalnızca bağlantı olarak tutulur. |

## 12. Ekran envanteri

| No | Ekran | Açık olduğu roller | İlgili FR |
|---|---|---|---|
| S01 | Açılış (oturum kontrolü) | Herkes | FR-AUTH-04 |
| S02 | Giriş (şifre sıfırlama diyaloğu dahil) | Herkes | FR-AUTH-02, 05, 06 |
| S03 | Kayıt | Herkes | FR-AUTH-01 |
| S04 | Ana Sayfa (role göre içerik) | Tüm roller | — |
| S05 | Profil | Tüm roller | FR-USER-01 |
| S06 | Ayarlar | Tüm roller | FR-USER-02, FR-AUTH-03 |
| S07 | Bildirimler | Tüm roller | FR-NOTIF-01 |
| S08 | Festival Dönemleri | Tüm roller | FR-FEST-01, 06 |
| S09 | Dönem Detayı | Tüm roller | FR-FEST-06, FR-AWD-03 |
| S10 | Dönem Formu (kategoriler dahil) | Direktör, Admin | FR-FEST-02–05 |
| S11 | Filmlerim | Yapımcı | FR-FILM-02 |
| S12 | Film Formu (ekip dahil) | Yapımcı | FR-FILM-01, 03 |
| S13 | Film Detayı | Tüm roller (seçki); sahibi (tümü) | FR-FILM-04, FR-SUB-01, FR-DISC-02 |
| S14 | Başvurularım | Yapımcı | FR-SUB-02–05 |
| S15 | Başvuru Detayı | Yapımcı (sahibi), Ön Eleme, Direktör, Admin | FR-SUB-06 |
| S16 | Ön Eleme Kuyruğu | Ön Eleme, Direktör, Admin | FR-SCR-01 |
| S17 | Ön Eleme Değerlendirme | Ön Eleme | FR-SCR-02 |
| S18 | Jüri Atama | Direktör, Admin | FR-JURY-01 |
| S19 | Jüri Değerlendirme Listesi | Jüri | FR-JURY-02 |
| S20 | Puanlama Formu | Jüri | FR-JURY-03, 04 |
| S21 | Ödül Yönetimi | Direktör, Admin | FR-AWD-01, 02 |
| S22 | Mekan Yönetimi | Direktör, Admin | FR-PROG-01 |
| S23 | Gösterim Programı | Tüm roller (düzenleme: Direktör) | FR-PROG-02, 03 |
| S24 | Keşfet (arama ve filtre) | Tüm roller | FR-DISC-01 |
| S25 | Favorilerim | Tüm roller | FR-DISC-02 |
| S26 | Kullanıcı Yönetimi | Admin | FR-USER-03–05 |
| S27 | Rol ve Yetki Yönetimi | Admin | FR-ROLE-01–04 |
| S28 | İstatistikler | Admin, Direktör | FR-STAT-01 |

Toplam: **28 ekran** (ders gereksinimi: en az 15).

## 13. Fonksiyonel olmayan gereksinimler

| Kod | Gereksinim |
|---|---|
| NFR-01 | Uygulama yalnızca internet bağlantısıyla çalışır; tüm veriler Firebase'de tutulur. |
| NFR-02 | Yetki kontrolleri Firestore Security Rules ile backend tarafında uygulanır. |
| NFR-03 | Veri gösteren her ekran loading, error ve empty durumlarını ele alır. |
| NFR-04 | Arayüz farklı telefon boyutlarında taşma olmadan çalışır. |
| NFR-05 | Uzun listeler sayfalı (en fazla 20 kayıt) yüklenir. |
| NFR-06 | Arayüz dili Türkçedir; hata mesajları kullanıcı dostudur. |
| NFR-07 | Şifreler uygulamada saklanmaz; kimlik doğrulama Firebase Authentication ile yapılır. |
| NFR-08 | Uygulama Android 8.0 ve üzeri cihazlarda çalışır. |