import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/roles.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/festival_models.dart';
import 'package:spotlight/models/jury_models.dart';
import 'package:spotlight/models/user_models.dart';
import 'package:spotlight/services/jury_service.dart';

AppUser _jury(String id, String name) {
  return AppUser(
    id: id,
    fullName: name,
    email: '$id@ornek.com',
    role: AppRoles.jury,
    isActive: true,
  );
}

JuryAssignment _assignment(String categoryId, String juryId) {
  return JuryAssignment(
    id: JuryAssignment.buildId('e1', categoryId, juryId),
    editionId: 'e1',
    categoryId: categoryId,
    categoryName: categoryId,
    juryId: juryId,
    juryName: juryId,
    assignedBy: 'director',
  );
}

Edition _edition(EditionStatus status) {
  return Edition(
    id: 'e1',
    festivalId: 'fest1',
    festivalName: 'SpotLight',
    year: 2027,
    title: 'SpotLight 2027',
    status: status,
    submissionStart: DateTime(2026, 12, 1),
    submissionEnd: DateTime(2027, 1, 31),
    festivalStart: DateTime(2027, 3, 1),
    festivalEnd: DateTime(2027, 3, 7),
    createdBy: 'admin',
  );
}

void main() {
  test('Atama kimliği dönem, kategori ve jüriden üretilir (DI-04)', () {
    expect(JuryAssignment.buildId('e1', 'c1', 'j1'), 'e1_c1_j1');
  });

  test('Kategoriye atanmış jüri seçim listesinde çıkmaz', () {
    final members = [_jury('j1', 'Ayşe'), _jury('j2', 'Burak')];
    final assignments = [_assignment('c1', 'j1'), _assignment('c2', 'j2')];

    final available = JuryService.availableJury(
      members: members,
      assignments: assignments,
      categoryId: 'c1',
    );

    expect(available.map((user) => user.id), ['j2']);
  });

  test('Tamamlanmış dönemde atama değiştirilemez', () {
    expect(JuryService.canManageAssignments(_edition(EditionStatus.completed)), isFalse);
    expect(JuryService.canManageAssignments(_edition(EditionStatus.judging)), isTrue);
    expect(JuryService.canManageAssignments(_edition(EditionStatus.screening)), isTrue);
  });
}