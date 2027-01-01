import 'package:flutter/material.dart';

import '../../core/constants/permissions.dart';
import '../admin/role_management_screen.dart';
import '../admin/user_management_screen.dart';
import '../award/award_management_screen.dart';
import '../common/coming_soon_screen.dart';
import '../discover/discover_screen.dart';
import '../discover/favorites_screen.dart';
import '../festival/edition_list_screen.dart';
import '../film/film_list_screen.dart';
import '../jury/jury_assignment_screen.dart';
import '../jury/jury_evaluation_screen.dart';
import '../notification/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/settings_screen.dart';
import '../program/program_screen.dart';
import '../program/venue_management_screen.dart';
import '../screening/screening_queue_screen.dart';
import '../stats/statistics_screen.dart';
import '../submission/submission_list_screen.dart';

enum MenuGroup {
  general('Genel'),
  management('Yönetim'),
  account('Hesap');

  const MenuGroup(this.label);

  final String label;
}

/// Menü elemanı. permission boşsa herkes görür.
/// builder boşsa ekran henüz yazılmamıştır; plannedIn adımında eklenecektir.
class AppMenuItem {
  const AppMenuItem({
    required this.title,
    required this.icon,
    required this.group,
    required this.plannedIn,
    this.permission,
    this.builder,
  });

  final String title;
  final IconData icon;
  final MenuGroup group;
  final String plannedIn;
  final String? permission;
  final WidgetBuilder? builder;

  Widget buildScreen(BuildContext context) {
    return builder?.call(context) ??
        ComingSoonScreen(title: title, plannedIn: plannedIn);
  }
}

/// Bkz. docs/05-ui-ux-guidelines.md §4
final List<AppMenuItem> appMenuItems = [
  AppMenuItem(
    title: 'Festival Dönemleri',
    icon: Icons.festival_outlined,
    group: MenuGroup.general,
    plannedIn: 'PDD-009',
    builder: (_) => const EditionListScreen(),
  ),
  AppMenuItem(
    title: 'Gösterim Programı',
    icon: Icons.event_outlined,
    group: MenuGroup.general,
    plannedIn: 'PDD-016',
    builder: (_) => const ProgramScreen(),
  ),
  AppMenuItem(
    title: 'Keşfet',
    icon: Icons.explore_outlined,
    group: MenuGroup.general,
    plannedIn: 'PDD-017',
    builder: (_) => const DiscoverScreen(),
  ),
  AppMenuItem(
    title: 'Favorilerim',
    icon: Icons.favorite_outline,
    group: MenuGroup.general,
    plannedIn: 'PDD-017',
    builder: (_) => const FavoritesScreen(),
  ),
  AppMenuItem(
    title: 'Filmlerim',
    icon: Icons.movie_outlined,
    group: MenuGroup.general,
    plannedIn: 'PDD-010',
    permission: AppPermissions.filmOwn,
    builder: (_) => const FilmListScreen(),
  ),
  AppMenuItem(
    title: 'Başvurularım',
    icon: Icons.assignment_outlined,
    group: MenuGroup.general,
    plannedIn: 'PDD-011',
    permission: AppPermissions.submissionOwn,
    builder: (_) => const SubmissionListScreen(),
  ),
  AppMenuItem(
    title: 'Ön Eleme Kuyruğu',
    icon: Icons.fact_check_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-012',
    permission: AppPermissions.submissionReview,
    builder: (_) => const ScreeningQueueScreen(),
  ),
  AppMenuItem(
    title: 'Jüri Değerlendirme',
    icon: Icons.star_outline,
    group: MenuGroup.management,
    plannedIn: 'PDD-014',
    permission: AppPermissions.scoreSubmit,
    builder: (_) => const JuryEvaluationScreen(),
  ),
  AppMenuItem(
    title: 'Jüri Atama',
    icon: Icons.group_add_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-013',
    permission: AppPermissions.juryAssign,
    builder: (_) => const JuryAssignmentScreen(),
  ),
  AppMenuItem(
    title: 'Ödül Yönetimi',
    icon: Icons.emoji_events_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-015',
    permission: AppPermissions.awardManage,
    builder: (_) => const AwardManagementScreen(),
  ),
  AppMenuItem(
    title: 'Mekan Yönetimi',
    icon: Icons.location_on_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-016',
    permission: AppPermissions.venueManage,
    builder: (_) => const VenueManagementScreen(),
  ),
  AppMenuItem(
    title: 'İstatistikler',
    icon: Icons.bar_chart_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-019',
    permission: AppPermissions.statsView,
    builder: (_) => const StatisticsScreen(),
  ),
  AppMenuItem(
    title: 'Kullanıcı Yönetimi',
    icon: Icons.manage_accounts_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-018',
    permission: AppPermissions.userManage,
    builder: (_) => const UserManagementScreen(),
  ),
  AppMenuItem(
    title: 'Rol ve Yetki Yönetimi',
    icon: Icons.admin_panel_settings_outlined,
    group: MenuGroup.management,
    plannedIn: 'PDD-019',
    permission: AppPermissions.roleManage,
    builder: (_) => const RoleManagementScreen(),
  ),
  AppMenuItem(
    title: 'Bildirimler',
    icon: Icons.notifications_outlined,
    group: MenuGroup.account,
    plannedIn: 'PDD-018',
    builder: (_) => const NotificationsScreen(),
  ),
  AppMenuItem(
    title: 'Profil',
    icon: Icons.person_outline,
    group: MenuGroup.account,
    plannedIn: 'PDD-008',
    builder: (_) => const ProfileScreen(),
  ),
  AppMenuItem(
    title: 'Ayarlar',
    icon: Icons.settings_outlined,
    group: MenuGroup.account,
    plannedIn: 'PDD-008',
    builder: (_) => const SettingsScreen(),
  ),
];

/// Kullanıcının yetkilerine göre görünen menü elemanları.
List<AppMenuItem> visibleMenuItems(bool Function(String permission) can) {
  return appMenuItems
      .where((item) => item.permission == null || can(item.permission!))
      .toList();
}

AppMenuItem menuItemByTitle(String title) {
  return appMenuItems.firstWhere((item) => item.title == title);
}