import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../models/film_models.dart';
import '../models/program_models.dart';

/// Favoriler. Bkz. FR-DISC-02
class FavoriteService {
  FavoriteService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _favorites =>
      _firestore.collection(Collections.favorites);

  Future<List<Favorite>> getMyFavorites(String userId) async {
    final snapshot = await _favorites.where('userId', isEqualTo: userId).get();
    final items = snapshot.docs
        .map((doc) => Favorite.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) => a.filmTitle.compareTo(b.filmTitle));
    return items;
  }

  /// Kurallar gereği tek doküman okuması yerine kullanıcı filtreli sorgu kullanılır.
  Future<bool> isFavorite({
    required String userId,
    required String filmId,
  }) async {
    final snapshot = await _favorites
        .where('userId', isEqualTo: userId)
        .where('filmId', isEqualTo: filmId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  /// DI-05: Kimlik {userId}_{filmId}; aynı film iki kez eklenemez.
  Future<void> add({required String userId, required Film film}) async {
    final favorite = Favorite(
      id: Favorite.buildId(userId, film.id),
      userId: userId,
      filmId: film.id,
      filmTitle: film.title,
      posterUrl: film.posterUrl,
    );
    await _favorites.doc(favorite.id).set({
      ...favorite.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> remove({required String userId, required String filmId}) {
    return _favorites.doc(Favorite.buildId(userId, filmId)).delete();
  }
}