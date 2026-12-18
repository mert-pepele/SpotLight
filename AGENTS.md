# SpotLight — Yapay Zekâ Geliştirme Kuralları

Bu kurallar, projede kod üreten her yapay zekâ aracı için geçerlidir.
Her promptla birlikte bu dosya da yapay zekâya verilir.

## Genel

1. Kod yazmadan önce `docs/` altındaki ilgili PDD dokümanlarını oku.
2. `docs/03-technical-architecture.md` içindeki katman ve isimlendirme kurallarına uy.
3. Promptun kapsamı dışında özellik geliştirme.
4. Çalışan özellikleri izinsiz değiştirme.
5. `03-technical-architecture.md` dosyasında listelenmeyen paketleri ekleme.
6. Belirsiz veya çelişkili bir gereksinim varsa tahmin etme, soru sor.

## Veri ve güvenlik

7. Veri modelini `docs/04-database-design.md` güncellenmeden değiştirme.
8. Yetkilendirmeyi yalnızca arayüzde buton gizleyerek yapma. Her yetki kuralı
   `firestore.rules` dosyasında da uygulanmalıdır.
9. Gizli bilgileri (şifre, servis hesabı anahtarı vb.) kaynak koda veya dokümana yazma.

## Mimari

10. Ekranlar Firebase'e doğrudan erişmez. Sıra her zaman: Ekran → Service → Firebase.
11. Durum yönetimi `setState` ile yapılır; ek durum yönetimi paketi kullanılmaz.
12. Her veri ekranında yükleniyor, hata ve boş durumları ele alınır
    (bkz. `03-technical-architecture.md` §5).
13. Kod içindeki isimler İngilizce, kullanıcıya görünen metinler Türkçe olur.

## PDD süreci

14. Her resmî prompt `docs/prompts/` altında numarasıyla (ör. `006-authentication.md`) saklanır.
15. Mimariyi veya gereksinimleri etkileyen değişikliklerde ilgili prompt ve doküman
    güncellenir, sürüm numarası artırılır ve değişiklik geçmişine bir satır eklenir.
    Eski hâli Git geçmişinde korunur.
16. Her adımın sonunda yapılan değişiklikleri ve test sonuçlarını prompt dosyasının
    "Sonuç" bölümüne yaz. Çalıştırılmamış bir testi başarılı olarak gösterme.