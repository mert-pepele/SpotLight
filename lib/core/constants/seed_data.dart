import 'permissions.dart';
import 'roles.dart';

/// İlk kurulumda roles ve permissions koleksiyonlarına yüklenen veriler.
/// Bkz. docs/06-authentication-authorization.md §2
class SeedData {
  SeedData._();

  static const permissions = <String, Map<String, String>>{
    AppPermissions.userManage: {
      'name': 'Kullanıcı yönetimi',
      'description': 'Kullanıcıları listeleme, rol değiştirme ve pasifleştirme',
      'module': 'USER',
    },
    AppPermissions.roleManage: {
      'name': 'Rol ve yetki yönetimi',
      'description': 'Rollerin yetkilerini açıp kapatma',
      'module': 'ROLE',
    },
    AppPermissions.festivalManage: {
      'name': 'Festival yönetimi',
      'description': 'Festival oluşturma ve düzenleme',
      'module': 'FEST',
    },
    AppPermissions.editionManage: {
      'name': 'Dönem ve kategori yönetimi',
      'description': 'Dönem oluşturma, durum değiştirme ve kategori yönetimi',
      'module': 'FEST',
    },
    AppPermissions.filmOwn: {
      'name': 'Kendi filmlerini yönetme',
      'description': 'Film ve ekip bilgisi ekleme, düzenleme, silme',
      'module': 'FILM',
    },
    AppPermissions.submissionOwn: {
      'name': 'Kendi başvurularını yönetme',
      'description': 'Başvuru oluşturma, gönderme ve geri çekme',
      'module': 'SUB',
    },
    AppPermissions.submissionReview: {
      'name': 'Başvuruları görüntüleme',
      'description': 'Tüm başvuruları ve ön eleme kararlarını görme',
      'module': 'SUB',
    },
    AppPermissions.screeningDecide: {
      'name': 'Ön eleme kararı',
      'description': 'Başvuruyu seçkiye alma veya reddetme',
      'module': 'SCR',
    },
    AppPermissions.juryAssign: {
      'name': 'Jüri atama',
      'description': 'Jüri üyelerini kategorilere atama',
      'module': 'JURY',
    },
    AppPermissions.scoreSubmit: {
      'name': 'Puan verme',
      'description': 'Atanan kategorideki seçki filmlerini puanlama',
      'module': 'JURY',
    },
    AppPermissions.scoreViewAll: {
      'name': 'Tüm puanları görme',
      'description': 'Jüri puanlarını ve ortalamaları görme',
      'module': 'JURY',
    },
    AppPermissions.awardManage: {
      'name': 'Ödül yönetimi',
      'description': 'Ödül tanımlama ve kazanan seçme',
      'module': 'AWD',
    },
    AppPermissions.venueManage: {
      'name': 'Mekan yönetimi',
      'description': 'Gösterim mekanlarını yönetme',
      'module': 'PROG',
    },
    AppPermissions.scheduleManage: {
      'name': 'Program yönetimi',
      'description': 'Gösterim programını yönetme',
      'module': 'PROG',
    },
    AppPermissions.notificationSend: {
      'name': 'Bildirim gönderme',
      'description': 'Başka kullanıcılar için bildirim oluşturma',
      'module': 'NOTIF',
    },
    AppPermissions.statsView: {
      'name': 'İstatistikleri görme',
      'description': 'Başvuru, puanlama ve kullanıcı istatistikleri',
      'module': 'STAT',
    },
    AppPermissions.auditView: {
      'name': 'Denetim kayıtlarını görme',
      'description': 'Kritik işlemlerin kayıtlarını görme',
      'module': 'STAT',
    },
  };

  static const roles = <String, Map<String, Object>>{
    AppRoles.admin: {
      'name': 'Admin',
      'description': 'Sistemin genel yönetimi; kullanıcılar, roller ve yetkiler',
      'selfRegister': false,
      'order': 1,
      'permissions': <String>[
        AppPermissions.userManage,
        AppPermissions.roleManage,
        AppPermissions.festivalManage,
        AppPermissions.editionManage,
        AppPermissions.submissionReview,
        AppPermissions.juryAssign,
        AppPermissions.scoreViewAll,
        AppPermissions.awardManage,
        AppPermissions.venueManage,
        AppPermissions.scheduleManage,
        AppPermissions.notificationSend,
        AppPermissions.statsView,
        AppPermissions.auditView,
      ],
    },
    AppRoles.director: {
      'name': 'Festival Direktörü',
      'description': 'Dönemler, kategoriler, jüri, ödüller, mekanlar ve program',
      'selfRegister': false,
      'order': 2,
      'permissions': <String>[
        AppPermissions.editionManage,
        AppPermissions.submissionReview,
        AppPermissions.juryAssign,
        AppPermissions.scoreViewAll,
        AppPermissions.awardManage,
        AppPermissions.venueManage,
        AppPermissions.scheduleManage,
        AppPermissions.notificationSend,
        AppPermissions.statsView,
      ],
    },
    AppRoles.screener: {
      'name': 'Ön Eleme Görevlisi',
      'description': 'Gönderilen başvuruları seçkiye alır veya reddeder',
      'selfRegister': false,
      'order': 3,
      'permissions': <String>[
        AppPermissions.submissionReview,
        AppPermissions.screeningDecide,
        AppPermissions.notificationSend,
      ],
    },
    AppRoles.jury: {
      'name': 'Jüri',
      'description': 'Atandığı kategorideki seçki filmlerini puanlar',
      'selfRegister': false,
      'order': 4,
      'permissions': <String>[AppPermissions.scoreSubmit],
    },
    AppRoles.filmmaker: {
      'name': 'Yapımcı',
      'description': 'Filmlerini oluşturur ve festivallere başvurur',
      'selfRegister': true,
      'order': 5,
      'permissions': <String>[
        AppPermissions.filmOwn,
        AppPermissions.submissionOwn,
      ],
    },
    AppRoles.viewer: {
      'name': 'İzleyici',
      'description': 'Programı, seçki filmlerini ve sonuçları görüntüler',
      'selfRegister': true,
      'order': 6,
      'permissions': <String>[],
    },
  };
}