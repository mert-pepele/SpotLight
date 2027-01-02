# NOTIF — Bildirimler

- Promptlar: [PDD-012](../prompts/012-screening.md), [PDD-018](../prompts/018-notifications-and-users.md)
- Gereksinimler: FR-NOTIF-01, FR-NOTIF-02

## Amaç

Önemli olaylarda kullanıcıya uygulama içi bildirim oluşturulması; kullanıcının bildirimlerini
listelemesi, okundu işaretlemesi ve silmesi.

## Ekranlar

| Ekran | Dosya | Kim kullanır |
|---|---|---|
| S07 Bildirimler | `lib/screens/notification/notifications_screen.dart` | Tüm roller |
| S04 Ana Sayfa → okunmamış rozeti | `lib/screens/home/home_screen.dart` | Tüm roller (ayarlarda kapatılabilir) |

## Veri

- `notifications` (`userId`, `title`, `message`, `type`, `isRead`)

## Bildirim oluşturan olaylar (FR-NOTIF-02)

| Olay | Kod |
|---|---|
| Başvuru seçkiye kaldı / reddedildi | `ScreeningService.decide` |
| Jüri ataması yapıldı | `JuryService.assign` |
| Rol değişti | `UserService.changeRole` |
| Sonuçlar yayınlandı, ödül kazanıldı | `AwardService.notifyResults` |

## Kod

- `NotificationService`: `send`, `getMyNotifications`, `getUnreadCount`, `markAsRead`, `markAllAsRead`, `delete`

## Yetkilendirme

| İşlem | Arayüz | Backend |
|---|---|---|
| Okuma / silme | Yalnızca kendi bildirimleri | read, delete: alıcı |
| Okundu işaretleme | — | update: alıcı, yalnızca `isRead` |
| Başkasına bildirim oluşturma | İlgili servislerde | create: kendisine veya `can('notification.send')`, `isRead == false` |

## Hata yönetimi ve validasyon

Servisler iş kuralı ihlallerinde Türkçe mesajlı `AppException` fırlatır; ekranlar bu mesajı SnackBar ile, yükleme hatalarını `ErrorView` ("Tekrar dene") ile gösterir. Security Rules'un reddettiği istekler de aynı yolla kullanıcıya hata olarak yansır.

- Bildirim oluşturma kullanıcı girdisi içermez; servisler tarafından üretilir.
- Silme iyimser yapılır: liste hemen güncellenir, sunucu hatasında liste yeniden yüklenir ve hata gösterilir.
- Ayarlarda bildirim tercihi kapalıysa rozet gizlenir, bildirimler kaydedilmeye devam eder.

## Diğer modüllerle ilişkiler

- **SCR, JURY, USER, AWD:** Bildirimleri oluşturan olaylar (yukarıdaki tablo).
- **USER:** `notificationsEnabled` tercihi ana sayfa rozetini kontrol eder.
- **ROLE:** Başkasına bildirim oluşturmak `notification.send` yetkisi ister.

## Testler

- Manuel: T-NOTIF-01, T-NOTIF-02, T-SCR-11, T-JURY-05, T-AWD-10, T-USER-08
