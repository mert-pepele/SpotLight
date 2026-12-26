import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/utils/app_exception.dart';
import '../models/film_models.dart';

/// Film ve ekip işlemleri. Bkz. FR-FILM-01 – 04
class FilmService {
  FilmService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _films =>
      _firestore.collection(Collections.films);
  CollectionReference<Map<String, dynamic>> get _crew =>
      _firestore.collection(Collections.crewMembers);
  CollectionReference<Map<String, dynamic>> get _submissions =>
      _firestore.collection(Collections.submissions);

  // ---------- Filmler ----------

  /// FR-FILM-02, BR-06: Yapımcı yalnızca kendi filmlerini listeler.
  Future<List<Film>> getMyFilms(String ownerId) async {
    final snapshot = await _films.where('ownerId', isEqualTo: ownerId).get();
    final items =
        snapshot.docs.map((doc) => Film.fromMap(doc.id, doc.data())).toList();
    items.sort(
      (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );
    return items;
  }

  Future<Film> getFilm(String id) async {
    final doc = await _films.doc(id).get();
    final data = doc.data();
    if (data == null) throw const AppException('Film bulunamadı.');
    return Film.fromMap(doc.id, data);
  }

  /// FR-FILM-01, FR-FILM-02
  Future<Film> saveFilm(Film film) async {
    final data = {
      ...film.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (film.id.isEmpty) {
      final ref = _films.doc();
      await ref.set({...data, 'createdAt': FieldValue.serverTimestamp()});
      return film.copyWith(id: ref.id);
    }
    await _films.doc(film.id).update(data);
    return film;
  }

  /// DI-06: Başvurusu olan film silinemez. DI-09: Ekip üyeleri de silinir.
  Future<void> deleteFilm(Film film) async {
    final submissions = await _submissions
        .where('filmId', isEqualTo: film.id)
        .where('ownerId', isEqualTo: film.ownerId)
        .limit(1)
        .get();
    if (submissions.docs.isNotEmpty) {
      throw const AppException('Başvurusu olan film silinemez.');
    }
    final crew = await _crew.where('filmId', isEqualTo: film.id).get();
    final batch = _firestore.batch();
    for (final doc in crew.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_films.doc(film.id));
    await batch.commit();
  }

  // ---------- Ekip ----------

  Future<List<CrewMember>> getCrew(String filmId) async {
    final snapshot = await _crew.where('filmId', isEqualTo: filmId).get();
    final items = snapshot.docs
        .map((doc) => CrewMember.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  /// FR-FILM-03
  Future<void> saveCrewMember(CrewMember member) async {
    if (member.id.isEmpty) {
      await _crew.add(member.toMap());
    } else {
      await _crew.doc(member.id).update(member.toMap());
    }
  }

  Future<void> deleteCrewMember(CrewMember member) {
    return _crew.doc(member.id).delete();
  }
}