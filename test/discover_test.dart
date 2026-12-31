import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/core/constants/statuses.dart';
import 'package:spotlight/models/film_models.dart';
import 'package:spotlight/models/submission_models.dart';
import 'package:spotlight/services/discover_service.dart';

Film _film(String id, String title, {String genre = 'Dram', String owner = 'Mert'}) {
  return Film(
    id: id,
    ownerId: 'u_$owner',
    ownerName: owner,
    title: title,
    synopsis: 'Özet',
    durationMinutes: 14,
    productionYear: 2026,
    language: 'Türkçe',
    genre: genre,
    videoUrl: 'https://vimeo.com/1',
    isPublic: true,
  );
}

Submission _submission(String filmId, String edition, String category) {
  return Submission(
    id: '${filmId}_$edition',
    filmId: filmId,
    filmTitle: filmId,
    ownerId: 'u1',
    editionId: edition,
    editionTitle: edition,
    categoryId: category,
    categoryName: category,
    status: SubmissionStatus.shortlisted,
  );
}

void main() {
  final catalog = DiscoverService.buildCatalog(
    [
      _film('f1', 'Son Kare'),
      _film('f2', 'Işıklar', genre: 'Belgesel', owner: 'Ayşe'),
      _film('f3', 'İstanbul Gecesi', genre: 'Animasyon'),
    ],
    [
      _submission('f1', 'SpotLight 2027', 'Kurmaca'),
      _submission('f2', 'SpotLight 2027', 'Belgesel'),
      _submission('f3', 'SpotLight 2026', 'Animasyon'),
    ],
  );

  test('Katalog filmleri seçki başvurularıyla birleştirir', () {
    final sonKare = catalog.firstWhere((item) => item.film.id == 'f1');
    expect(sonKare.editionTitles, {'SpotLight 2027'});
    expect(sonKare.categoryNames, {'Kurmaca'});
  });

  test('Türkçe büyük harfler doğru küçültülür', () {
    expect(DiscoverService.normalize('İSTANBUL'), 'istanbul');
    expect(DiscoverService.normalize('IŞIK'), 'ışık');
  });

  test('Arama film adında ve yapımcı adında yapılır', () {
    final byTitle = DiscoverService.filterCatalog(catalog, query: 'İSTANBUL');
    expect(byTitle.map((item) => item.film.id), ['f3']);

    final byOwner = DiscoverService.filterCatalog(catalog, query: 'ayşe');
    expect(byOwner.map((item) => item.film.id), ['f2']);
  });

  test('Tür filtresi uygulanır', () {
    final result = DiscoverService.filterCatalog(catalog, genre: 'Belgesel');
    expect(result.map((item) => item.film.id), ['f2']);
  });

  test('Dönem ve kategori filtreleri birlikte uygulanır', () {
    final result = DiscoverService.filterCatalog(
      catalog,
      edition: 'SpotLight 2027',
      category: 'Kurmaca',
    );
    expect(result.map((item) => item.film.id), ['f1']);
  });

  test('Eşleşme yoksa boş liste döner', () {
    expect(DiscoverService.filterCatalog(catalog, query: 'xyz'), isEmpty);
  });
}