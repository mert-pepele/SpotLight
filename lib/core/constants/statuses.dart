/// Festival dönemi durumları. Bkz. docs/02-functional-requirements.md §2.1
enum EditionStatus {
  draft('Taslak'),
  open('Başvuruya açık'),
  screening('Ön elemede'),
  judging('Jüri değerlendirmesinde'),
  completed('Tamamlandı');

  const EditionStatus(this.label);

  final String label;

  static EditionStatus fromValue(String? value) {
    return EditionStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => EditionStatus.draft,
    );
  }

  /// Bir sonraki durum. Son durumdaysa null döner (geçişler yalnızca ileri yönlü).
  EditionStatus? get next {
    final nextIndex = index + 1;
    if (nextIndex >= EditionStatus.values.length) return null;
    return EditionStatus.values[nextIndex];
  }
}

/// Başvuru durumları. Bkz. docs/02-functional-requirements.md §2.2
enum SubmissionStatus {
  draft('Taslak'),
  submitted('Gönderildi'),
  withdrawn('Geri çekildi'),
  shortlisted('Seçkiye kaldı'),
  rejected('Reddedildi');

  const SubmissionStatus(this.label);

  final String label;

  static SubmissionStatus fromValue(String? value) {
    return SubmissionStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => SubmissionStatus.draft,
    );
  }
}