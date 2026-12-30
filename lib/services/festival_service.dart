import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../models/festival_models.dart';
import '../models/system_models.dart';
import 'audit_service.dart';
import 'award_service.dart';

/// Festival, dönem ve kategori işlemleri. Bkz. FR-FEST-01 – 06
class FestivalService {
  FestivalService({FirebaseFirestore? firestore, AuditService? auditService})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _audit = auditService ?? AuditService();

  final FirebaseFirestore _firestore;
  final AuditService _audit;

  CollectionReference<Map<String, dynamic>> get _festivals =>
      _firestore.collection(Collections.festivals);
  CollectionReference<Map<String, dynamic>> get _editions =>
      _firestore.collection(Collections.editions);
  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection(Collections.categories);
  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection(Collections.submissions);

  // ---------- Festivaller ----------

  Future<List<Festival>> getFestivals() async {
    final snapshot = await _festivals.get();
    final items = snapshot.docs
        .map((doc) => Festival.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  /// FR-FEST-01
  Future<void> saveFestival(Festival festival) async {
    final data = {
      ...festival.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (festival.id.isEmpty) {
      await _festivals.add({...data, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await _festivals.doc(festival.id).update(data);
    }
  }

  // ---------- Dönemler ----------

  /// FR-FEST-06. BR-14: Yönetici olmayanlar taslak dönemleri sorgulamaz.
  Future<List<Edition>> getEditions({required bool includeDrafts}) async {
    final Query<Map<String, dynamic>> query = includeDrafts
        ? _editions
        : _editions.where('status', isNotEqualTo: EditionStatus.draft.name);
    final snapshot = await query.get();
    final items = snapshot.docs
        .map((doc) => Edition.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => b.festivalStart.compareTo(a.festivalStart));
    return items;
  }

  Future<Edition> getEdition(String id) async {
    final doc = await _editions.doc(id).get();
    final data = doc.data();
    if (data == null) throw const AppException('Dönem bulunamadı.');
    return Edition.fromMap(doc.id, data);
  }

  /// FR-FEST-02, FR-FEST-03
  Future<Edition> saveEdition(Edition edition) async {
    final data = {
      ...edition.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (edition.id.isEmpty) {
      final ref = _editions.doc();
      await ref.set({...data, 'createdAt': FieldValue.serverTimestamp()});
      return edition.copyWith(id: ref.id);
    }
    await _editions.doc(edition.id).update(data);
    return edition;
  }


  Future<Edition> advanceStatus(Edition edition) async {
    final next = edition.status.next;
    if (next == null) throw const AppException('Dönem zaten tamamlandı.');
    await _editions.doc(edition.id).update({
      'status': next.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await _audit.log(
      action: AuditLog.actionEditionStatusChanged,
      targetCollection: Collections.editions,
      targetId: edition.id,
      details: '${edition.title}: ${edition.status.label} → ${next.label}',
    );
    final updated = edition.copyWith(status: next);
    if (next == EditionStatus.completed) {
      await AwardService(firestore: _firestore).notifyResults(updated);
    }
    return updated;
  }

  /// FR-FEST-04, DI-07: Yalnızca taslak ve başvurusu olmayan dönem silinir.
  Future<void> deleteEdition(Edition edition) async {
    if (edition.status != EditionStatus.draft) {
      throw const AppException('Yalnızca taslak dönemler silinebilir.');
    }
    if (await _hasSubmissions('editionId', edition.id)) {
      throw const AppException('Başvurusu olan dönem silinemez.');
    }
    final categories =
        await _categories.where('editionId', isEqualTo: edition.id).get();
    final batch = _firestore.batch();
    for (final doc in categories.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_editions.doc(edition.id));
    await batch.commit();
  }

  // ---------- Kategoriler ----------

  Future<List<FilmCategory>> getCategories(String editionId) async {
    final snapshot =
        await _categories.where('editionId', isEqualTo: editionId).get();
    final items = snapshot.docs
        .map((doc) => FilmCategory.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  /// FR-FEST-05
  Future<void> saveCategory(FilmCategory category) async {
    if (category.id.isEmpty) {
      await _categories.add({
        ...category.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _categories.doc(category.id).update(category.toMap());
    }
  }

  /// DI-07: Başvurusu olan kategori silinemez.
  Future<void> deleteCategory(FilmCategory category) async {
    if (await _hasSubmissions('categoryId', category.id)) {
      throw const AppException('Başvurusu olan kategori silinemez.');
    }
    await _categories.doc(category.id).delete();
  }

  Future<bool> _hasSubmissions(String field, String id) async {
    final snapshot =
        await _submissions.where(field, isEqualTo: id).limit(1).get();
    return snapshot.docs.isNotEmpty;
  }

  /// Dönem tarihlerinin tutarlılığı. Hata yoksa null döner.
  static String? validateDates({
    required DateTime submissionStart,
    required DateTime submissionEnd,
    required DateTime festivalStart,
    required DateTime festivalEnd,
  }) {
    if (!submissionStart.isBefore(submissionEnd)) {
      return 'Başvuru başlangıcı bitişten önce olmalıdır.';
    }
    if (submissionEnd.isAfter(festivalStart)) {
      return 'Başvurular festival başlamadan kapanmalıdır.';
    }
    if (festivalEnd.isBefore(festivalStart)) {
      return 'Festival bitişi başlangıçtan önce olamaz.';
    }
    return null;
  }
}