# 00 — Geliştirme Planı

Her commit bir PDD promptuna karşılık gelir.

**Sürüm 2 (25.12.2026):** Teslim tarihi 03.01.2027 olarak belirlendi; kalan commitler
yeniden tarihlendirildi. 03.01 tampon gün olarak bırakıldı.

| Tarih | Commit | Prompt | İçerik | Ekranlar | Durum |
|---|---|---|---|---|---|
| 14.12 | — | PDD-001 | Proje kurulumu ve mimari standartlar | — | ✅ |
| 14.12 | — | PDD-002 | Proje kapsamı ve fonksiyonel gereksinimler | — | ✅ |
| 18.12 | 1 | PDD-001 v1.1 | Mimari sadeleştirme, geliştirme planı | — | ✅ |
| 18.12 | 2 | PDD-003 | Veritabanı tasarımı (18 koleksiyon) | — | ✅ |
| 21.12 | 3 | PDD-004 | Firebase projesi ve bağlantı | — | ✅ |
| 21.12 | 4 | PDD-005 | Modeller ve sabitler | — | ✅ |
| 22.12 | 5 | PDD-006 | Kimlik doğrulama | S01–S03 | ✅ |
| 25.12 | 6 | PDD-007 | Rol–yetki matrisi ve Security Rules | — | ✅ |
| 25.12 | 7 | PDD-008 | Ana sayfa, menü, profil, ayarlar, UI rehberi | S04–S06 | ✅ |
| 26.12 | 8 | PDD-009 | Festival, dönem ve kategori yönetimi | S08–S10 | ✅ |
| 26.12 | 9 | PDD-010 | Filmler ve ekip üyeleri | S11–S13 | ✅ |
| 27.12 | 10 | PDD-011 | Başvurular | S14–S15 | ⏳ |
| 28.12 | 11 | PDD-012 | Ön eleme, bildirim ve denetim kaydı servisleri | S16–S17 | ⏳ |
| 28.12 | 12 | PDD-013 | Jüri atama | S18 | ⏳ |
| 29.12 | 13 | PDD-014 | Jüri puanlama | S19–S20 | ⏳ |
| 30.12 | 14 | PDD-015 | Ödül yönetimi ve sonuçlar | S21 | ⏳ |
| 30.12 | 15 | PDD-016 | Mekanlar ve gösterim programı | S22–S23 | ⏳ |
| 31.12 | 16 | PDD-017 | Keşfet ve favoriler | S24–S25 | ⏳ |
| 01.01 | 17 | PDD-018 | Bildirimler ve kullanıcı yönetimi | S07, S26 | ⏳ |
| 01.01 | 18 | PDD-019 | Rol/yetki yönetimi ve istatistikler | S27–S28 | ⏳ |
| 02.01 | 19 | PDD-020 | Testler ve yetki senaryoları | — | ⏳ |
| 02.01 | 20 | PDD-021 | Son kontrol, izlenebilirlik, demo hesapları | — | ⏳ |
| 03.01 | — | — | Teslim ve tampon | — | ⏳ |

## Her commit'in düzeni

1. Prompt dosyası: `docs/prompts/0xx-....md`
2. Varsa modül dokümanı
3. Kod
4. `flutter analyze` ve `flutter test`
5. Prompt dosyasının "Sonuç" bölümünün doldurulması
6. Commit mesajı: `PDD-0xx - <kısa açıklama>`