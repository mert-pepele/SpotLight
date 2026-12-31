import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collections.dart';
import '../core/constants/statuses.dart';
import '../models/film_models.dart';
import '../models/submission_models.dart';

/// Keşfet ekranındaki bir film ve seçkiye kaldığı dönemler/kategoriler.
class CatalogItem {
  const CatalogItem({
    required this.film,
    required this.editionTitles,
    required this.categoryNames,
  });

  final Film film;
  final Set<String> editionTitles;
  final Set<String> categoryNames;
}

/// Seçki filmlerinde arama ve filtreleme. Bkz. FR-DISC-01
class DiscoverService {
  DiscoverService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<CatalogItem>> getCatalog() async {
    final films = await _firestore
        .collection(Collections.films)
        .where('isPublic', isEqualTo: true)
        .get();
    final submissions = await _firestore
        .collection(Collections.submissions)
        .where('status', isEqualTo: SubmissionStatus.shortlisted.name)
        .get();
    return buildCatalog(
      films.docs.map((doc) => Film.fromMap(doc.id, doc.data())).toList(),
      submissions.docs
          .map((doc) => Submission.fromMap(doc.id, doc.data()))
          .toList(),
    );
  }

  // ---------- Kurallar (birim testleriyle doğrulanır) ----------

  static List<CatalogItem> buildCatalog(
    List<Film> films,
    List<Submission> submissions,
  ) {
    final items = films.map((film) {
      final related = submissions.where((item) => item.filmId == film.id);
      return CatalogItem(
        film: film,
        editionTitles: related.map((item) => item.editionTitle).toSet(),
        categoryNames: related.map((item) => item.categoryName).toSet(),
      );
    }).toList();
    items.sort((a, b) => a.film.title.compareTo(b.film.title));
    return items;
  }

  /// Türkçe büyük harfleri (İ, I) doğru küçülterek karşılaştırma metni üretir.
  static String normalize(String text) {
    return text
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .trim();
  }

  static List<CatalogItem> filterCatalog(
    List<CatalogItem> items, {
    String query = '',
    String? genre,
    String? edition,
    String? category,
  }) {
    final normalizedQuery = normalize(query);
    return items.where((item) {
      if (normalizedQuery.isNotEmpty &&
          !normalize(item.film.title).contains(normalizedQuery) &&
          !normalize(item.film.ownerName).contains(normalizedQuery)) {
        return false;
      }
      if (genre != null && item.film.genre != genre) return false;
      if (edition != null && !item.editionTitles.contains(edition)) return false;
      if (category != null && !item.categoryNames.contains(category)) {
        return false;
      }
      return true;
    }).toList();
  }
}