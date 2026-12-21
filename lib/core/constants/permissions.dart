/// Yetki kodları. permissions koleksiyonunun doküman kimlikleriyle aynıdır.
/// Bkz. docs/04-database-design.md §5
class AppPermissions {
  AppPermissions._();

  static const userManage = 'user.manage';
  static const roleManage = 'role.manage';
  static const festivalManage = 'festival.manage';
  static const editionManage = 'edition.manage';
  static const filmOwn = 'film.own';
  static const submissionOwn = 'submission.own';
  static const submissionReview = 'submission.review';
  static const screeningDecide = 'screening.decide';
  static const juryAssign = 'jury.assign';
  static const scoreSubmit = 'score.submit';
  static const scoreViewAll = 'score.view_all';
  static const awardManage = 'award.manage';
  static const venueManage = 'venue.manage';
  static const scheduleManage = 'schedule.manage';
  static const notificationSend = 'notification.send';
  static const statsView = 'stats.view';
  static const auditView = 'audit.view';
}