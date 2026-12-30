import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../core/utils/app_exception.dart';
import '../core/utils/date_utils.dart';
import '../models/festival_models.dart';
import '../models/program_models.dart';
import '../models/submission_models.dart';

/// Mekan ve gösterim programı işlemleri. Bkz. FR-PROG-01 – 03
class ProgramService {
  ProgramService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _venues =>
      _firestore.collection(Collections.venues);
  CollectionReference<Map<String, dynamic>> get _screenings =>
      _firestore.collection(Collections.screenings);
  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection(Collections.submissions);

  // ---------- Mekanlar ----------

  Future<List<Venue>> getVenues() async {
    final snapshot = await _venues.get();
    final items =
        snapshot.docs.map((doc) => Venue.fromMap(doc.id, doc.data())).toList();
    items.sort((a, b) => a.name.compareTo(b.name));
    return items;
  }

  /// FR-PROG-01
  Future<void> saveVenue(Venue venue) async {
    if (venue.id.isEmpty) {
      await _venues.add({
        ...venue.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _venues.doc(venue.id).update(venue.toMap());
    }
  }

  /// DI-08: Gösterimi olan mekan silinemez.
  Future<void> deleteVenue(Venue venue) async {
    final screenings =
        await _screenings.where('venueId', isEqualTo: venue.id).limit(1).get();
    if (screenings.docs.isNotEmpty) {
      throw const AppException('Gösterimi olan mekan silinemez.');
    }
    await _venues.doc(venue.id).delete();
  }

  // ---------- Gösterimler ----------

  /// FR-PROG-03
  Future<List<Screening>> getScreenings(String editionId) async {
    final snapshot =
        await _screenings.where('editionId', isEqualTo: editionId).get();
    final items = snapshot.docs
        .map((doc) => Screening.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.startTime.compareTo(b.startTime));
    return items;
  }

  /// BR-12: Programa yalnızca seçki filmleri eklenebilir.
  Future<List<Submission>> getShortlisted(String editionId) async {
    final snapshot = await _submissions
        .where('editionId', isEqualTo: editionId)
        .where('status', isEqualTo: SubmissionStatus.shortlisted.name)
        .get();
    return snapshot.docs
        .map((doc) => Submission.fromMap(doc.id, doc.data()))
        .toList();
  }

  /// FR-PROG-02, BR-12
  Future<void> saveScreening(
    Screening screening, {
    required Edition edition,
    required List<Screening> existing,
  }) async {
    final error =
        validateScreening(screening, edition: edition, existing: existing);
    if (error != null) throw AppException(error);
    if (screening.id.isEmpty) {
      await _screenings.add({
        ...screening.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _screenings.doc(screening.id).update(screening.toMap());
    }
  }

  Future<void> deleteScreening(Screening screening) {
    return _screenings.doc(screening.id).delete();
  }

  /// Festival tarihleri ve salon çakışması kontrolü. Hata yoksa null döner.
  static String? validateScreening(
    Screening candidate, {
    required Edition edition,
    required List<Screening> existing,
  }) {
    final firstDay = DateTime(
      edition.festivalStart.year,
      edition.festivalStart.month,
      edition.festivalStart.day,
    );
    if (candidate.startTime.isBefore(firstDay) ||
        candidate.startTime.isAfter(edition.festivalEnd)) {
      return 'Gösterim festival tarihleri içinde olmalıdır '
          '(${formatDate(edition.festivalStart)} – ${formatDate(edition.festivalEnd)}).';
    }
    final conflict = existing.where(candidate.overlapsWith).firstOrNull;
    if (conflict != null) {
      return '${conflict.venueName} salonunda ${formatTime(conflict.startTime)} '
          'saatinde "${conflict.filmTitle}" gösterimi var.';
    }
    return null;
  }
}