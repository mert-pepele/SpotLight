import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/permissions.dart';
import 'package:spotlight/core/constants/roles.dart';
import 'package:spotlight/core/constants/seed_data.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/jury_models.dart';
import 'package:spotlight/models/submission_models.dart';
import 'package:spotlight/models/user_models.dart';
import 'package:spotlight/services/role_service.dart';
import 'package:spotlight/services/stats_service.dart';

List<String> _defaults(String role) =>
    SeedData.roles[role]!['permissions']! as List<String>;

Submission _submission(
  String id,
  String categoryId,
  String categoryName,
  SubmissionStatus status,
) {
  return Submission(
    id: id,
    filmId: 'f_$id',
    filmTitle: 'Film $id',
    ownerId: 'o1',
    editionId: 'e1',
    editionTitle: 'SpotLight 2027',
    categoryId: categoryId,
    categoryName: categoryName,
    status: status,
  );
}

JuryAssignment _assignment(
  String juryId,
  String juryName,
  String categoryId,
  String categoryName,
) {
  return JuryAssignment(
    id: 'e1_${categoryId}_$juryId',
    editionId: 'e1',
    categoryId: categoryId,
    categoryName: categoryName,
    juryId: juryId,
    juryName: juryName,
    assignedBy: 'admin',
  );
}

Score _score(String submissionId, String juryId, String categoryId) {
  return Score(
    id: '${submissionId}_$juryId',
    submissionId: submissionId,
    editionId: 'e1',
    categoryId: categoryId,
    juryId: juryId,
    story: 8,
    direction: 7,
    cinematography: 9,
    sound: 6,
    impact: 8,
  );
}

void main() {
  group('Rol yetkileri (FR-ROLE-02)', () {
    test('Admin rolünden kilitli yetkiler kaldırılamaz', () {
      final permissions = _defaults(AppRoles.admin)
          .where((code) => code != AppPermissions.roleManage)
          .toList();
      expect(
        RoleService.validatePermissions(
          roleId: AppRoles.admin,
          permissions: permissions,
        ),
        isNotNull,
      );
    });

    test('Tanımsız yetki reddedilir', () {
      expect(
        RoleService.validatePermissions(
          roleId: AppRoles.jury,
          permissions: [AppPermissions.scoreSubmit, 'film.delete_all'],
        ),
        isNotNull,
      );
    });

    test('Geçerli yetki listesi kabul edilir', () {
      final director = _defaults(AppRoles.director)
          .where((code) => code != AppPermissions.statsView)
          .toList();
      expect(
        RoleService.validatePermissions(
          roleId: AppRoles.director,
          permissions: director,
        ),
        isNull,
      );
      expect(
        RoleService.validatePermissions(
          roleId: AppRoles.viewer,
          permissions: [],
        ),
        isNull,
      );
    });

    test('Yetki farkı hesaplanır ve sabit sıraya dizilir', () {
      final diff = RoleService.diffPermissions(
        [AppPermissions.scoreSubmit],
        [AppPermissions.statsView, AppPermissions.filmOwn],
      );
      expect(diff.added, [AppPermissions.filmOwn, AppPermissions.statsView]);
      expect(diff.removed, [AppPermissions.scoreSubmit]);
      expect(
        RoleService.orderPermissions([
          AppPermissions.auditView,
          AppPermissions.userManage,
          AppPermissions.userManage,
        ]),
        [AppPermissions.userManage, AppPermissions.auditView],
      );
    });
  });

  group('İstatistikler (FR-STAT-01)', () {
    final submissions = [
      _submission('s1', 'c1', 'Kurmaca', SubmissionStatus.shortlisted),
      _submission('s2', 'c1', 'Kurmaca', SubmissionStatus.rejected),
      _submission('s3', 'c2', 'Belgesel', SubmissionStatus.shortlisted),
      _submission('s4', 'c2', 'Belgesel', SubmissionStatus.draft),
      _submission('s5', 'c1', 'Kurmaca', SubmissionStatus.shortlisted),
    ];

    test('Başvurular duruma ve kategoriye göre sayılır', () {
      final byStatus = StatsService.countByStatus(submissions);
      expect(byStatus[SubmissionStatus.shortlisted], 3);
      expect(byStatus[SubmissionStatus.draft], 1);
      expect(byStatus[SubmissionStatus.withdrawn], 0);

      final byCategory = StatsService.countByCategory(submissions);
      expect(byCategory, {'Belgesel': 1, 'Kurmaca': 3});
      expect(byCategory.keys, ['Belgesel', 'Kurmaca']);
    });

    test('Jüri puanlama ilerlemesi yalnızca seçki filmleriyle hesaplanır', () {
      final progress = StatsService.juryProgress(
        assignments: [
          _assignment('j1', 'Ayşe', 'c1', 'Kurmaca'),
          _assignment('j2', 'Can', 'c2', 'Belgesel'),
        ],
        submissions: submissions,
        scores: [
          _score('s1', 'j1', 'c1'),
          _score('s2', 'j1', 'c1'),
          _score('s3', 'j2', 'c2'),
        ],
      );
      expect(
        progress.map((item) => '${item.juryName}:${item.scored}/${item.total}'),
        ['Can:1/1', 'Ayşe:1/2'],
      );
      expect(progress.first.isDone, isTrue);
      expect(progress.last.isDone, isFalse);
    });

    test('Kullanıcılar rollere göre sayılır', () {
      const users = [
        AppUser(
          id: 'u1',
          fullName: 'Mert',
          email: 'mert@ornek.com',
          role: AppRoles.admin,
          isActive: true,
        ),
        AppUser(
          id: 'u2',
          fullName: 'Ayşe',
          email: 'ayse@ornek.com',
          role: AppRoles.jury,
          isActive: true,
        ),
        AppUser(
          id: 'u3',
          fullName: 'Can',
          email: 'can@ornek.com',
          role: AppRoles.jury,
          isActive: false,
        ),
      ];
      final counts = StatsService.countByRole(users);
      expect(counts[AppRoles.jury], 2);
      expect(counts[AppRoles.viewer], 0);
      expect(counts.keys, AppRoles.all);
    });
  });
}