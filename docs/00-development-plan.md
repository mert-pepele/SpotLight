# 00 — Geliştirme Planı

Proje 18–27 Aralık 2026 tarihleri arasında, günde yaklaşık iki commit ile geliştirilir.
Her commit bir PDD promptuna karşılık gelir.

| Gün | Tarih | Commit | Prompt | İçerik | Ekranlar | Durum |
|---|---|---|---|---|---|---|
| 0 | 14.12 | — | PDD-001 | Proje kurulumu ve mimari standartlar | — | ✅ |
| 0 | 14.12 | — | PDD-002 | Proje kapsamı ve fonksiyonel gereksinimler | — | ✅ |
| 1 | 18.12 | 1 | PDD-001 v1.1 | Mimari sadeleştirme, geliştirme planı | — | ✅ |
| 1 | 18.12 | 2 | PDD-003 | Veritabanı tasarımı (18 koleksiyon) | — | ✅ |
| 2 | 19.12 | 3 | PDD-004 | Firebase projesi ve bağlantı | — | ✅ |
| 2 | 19.12 | 4 | PDD-005 | Modeller ve sabitler | — | ✅ |
| 3 | 20.12 | 5 | PDD-006 | Kimlik doğrulama | S01–S03 | ✅ |
| 3 | 20.12 | 6 | PDD-007 | Rol–yetki matrisi ve Security Rules | — | ✅ |
| 4 | 21.12 | 7 | PDD-008 | Ana sayfa, menü, profil, ayarlar, UI rehberi | S04–S06 | ⏳ |
| 4 | 21.12 | 8 | PDD-009 | Festival, dönem ve kategori yönetimi | S08–S10 | ⏳ |
| 5 | 22.12 | 9 | PDD-010 | Filmler ve ekip üyeleri | S11–S13 | ⏳ |
| 5 | 22.12 | 10 | PDD-011 | Başvurular | S14–S15 | ⏳ |
| 6 | 23.12 | 11 | PDD-012 | Ön eleme, bildirim ve denetim kaydı servisleri | S16–S17 | ⏳ |
| 6 | 23.12 | 12 | PDD-013 | Jüri atama | S18 | ⏳ |
| 7 | 24.12 | 13 | PDD-014 | Jüri puanlama | S19–S20 | ⏳ |
| 7 | 24.12 | 14 | PDD-015 | Ödül yönetimi ve sonuçlar | S21 | ⏳ |
| 8 | 25.12 | 15 | PDD-016 | Mekanlar ve gösterim programı | S22–S23 | ⏳ |
| 8 | 25.12 | 16 | PDD-017 | Keşfet ve favoriler | S24–S25 | ⏳ |
| 9 | 26.12 | 17 | PDD-018 | Bildirimler ve kullanıcı yönetimi | S07, S26 | ⏳ |
| 9 | 26.12 | 18 | PDD-019 | Rol/yetki yönetimi ve istatistikler | S27–S28 | ⏳ |
| 10 | 27.12 | 19 | PDD-020 | Testler ve yetki senaryoları | — | ⏳ |
| 10 | 27.12 | 20 | PDD-021 | Son kontrol, izlenebilirlik, demo hesapları | — | ⏳ |

## Her commit'in düzeni

1. Prompt dosyası: `docs/prompts/0xx-....md`
2. Varsa modül dokümanı: `docs/modules/....md`
3. Kod
4. `flutter analyze` ve `flutter test`
5. Prompt dosyasının "Sonuç" bölümünün doldurulması
6. Commit mesajı: `PDD-0xx - <kısa açıklama>`