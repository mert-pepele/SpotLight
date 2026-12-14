# SpotLight — Yapay Zekâ Geliştirme Kuralları

Bu kurallar, projede kod üreten her yapay zekâ aracı için geçerlidir.
Her promptla birlikte bu dosya da yapay zekâya verilir.

## Genel

1. Kod yazmadan önce `docs/` altındaki ilgili PDD dokümanlarını oku.
2. `docs/03-technical-architecture.md` içindeki katman ve isimlendirme kurallarına uy.
3. Promptun kapsamı dışında özellik geliştirme.
4. Çalışan özellikleri izinsiz değiştirme.
5. Yeni paket eklemeden önce gerekçesini yaz ve onay iste.
6. Belirsiz veya çelişkili bir gereksinim varsa tahmin etme, soru sor.

## Veri ve güvenlik

7. Veri modelini `docs/04-database-design.md` güncellenmeden değiştirme.
8. Yetkilendirmeyi yalnızca arayüzde buton gizleyerek yapma. Her yetki kuralı
   `firestore.rules` dosyasında da uygulanmalıdır.
9. Gizli bilgileri (şifre, servis hesabı anahtarı vb.) kaynak koda veya dokümana yazma.

## Mimari

10. Ekranlar Firebase'e doğrudan erişmez. Sıra her zaman:
    Ekran → Provider → Repository → Service → Firebase.
11. Her veri ekranında yükleniyor (loading), hata (error) ve boş (empty) durumları ele alınır.
12. Kod içindeki isimler İngilizce, kullanıcıya görünen metinler Türkçe olur.

## PDD süreci

13. Her resmî prompt `docs/prompts/` altında numarasıyla (ör. `005-authentication.md`) saklanır.
14. Revizyonlar eski promptun üzerine yazılmaz; `005-R01-...md` gibi ayrı dosyada tutulur.
15. Her adımın sonunda yapılan değişiklikleri ve test sonuçlarını raporla.
    Çalıştırılmamış bir testi başarılı olarak gösterme.