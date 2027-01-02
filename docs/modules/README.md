# Modül Dokümanları

Her modül dokümanı; amacı, ekranları, kullandığı koleksiyonları, kod dosyalarını, yetkilendirme
kurallarını (arayüz ve backend), hata yönetimi ve validasyon kurallarını, diğer modüllerle
ilişkilerini ve testlerini bir arada gösterir. Tüm modüller `../../AGENTS.md` ve
`../03-technical-architecture.md` §6'daki kodlama standartlarına uyar. Gereksinim kodları
`../02-functional-requirements.md`, koleksiyonlar `../04-database-design.md`, yetki matrisi
`../06-authentication-authorization.md`, test sonuçları `../07-test-report.md` dosyasındadır.

| Kod | Modül | Ekranlar | Prompt | Doküman |
|---|---|---|---|---|
| AUTH | Kimlik doğrulama | S01–S03 | PDD-006 | [auth.md](auth.md) |
| USER | Profil, ayarlar, kullanıcı yönetimi | S05, S06, S26 | PDD-008, PDD-018 | [user.md](user.md) |
| ROLE | Rol ve yetki yönetimi | S04 (menü), S27 | PDD-007, PDD-008, PDD-019 | [role.md](role.md) |
| FEST | Festival, dönem, kategori | S08–S10 | PDD-009 | [festival.md](festival.md) |
| FILM | Film ve ekip | S11–S13 | PDD-010 | [film.md](film.md) |
| SUB | Başvuru | S14, S15 | PDD-011 | [submission.md](submission.md) |
| SCR | Ön eleme | S16, S17 | PDD-012 | [screening.md](screening.md) |
| JURY | Jüri atama ve puanlama | S18–S20 | PDD-013, PDD-014 | [jury.md](jury.md) |
| AWD | Ödüller ve sonuçlar | S21, S09 | PDD-015 | [award.md](award.md) |
| PROG | Mekan ve gösterim programı | S22, S23 | PDD-016 | [program.md](program.md) |
| DISC | Keşfet ve favoriler | S24, S25 | PDD-017 | [discover.md](discover.md) |
| NOTIF | Bildirimler | S07, S04 (rozet) | PDD-012, PDD-018 | [notification.md](notification.md) |
| STAT | İstatistik ve denetim kaydı | S28 | PDD-012, PDD-019 | [statistics.md](statistics.md) |

Ortak bileşenler: `lib/widgets/state_views.dart` (yükleniyor / hata / boş durumları),
`status_chip.dart`, `confirm_dialog.dart`; `lib/services/session_service.dart` (oturum ve `can()`).
