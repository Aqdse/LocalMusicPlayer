class AlbumRecord {
  const AlbumRecord({
    required this.albumId,
    required this.title,
    required this.normalizedTitle,
    required this.releaseYear,
    required this.releaseDate,
    required this.albumType,
    required this.edition,
    required this.label,
    required this.catalogNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  final String albumId;
  final String title;
  final String normalizedTitle;
  final int? releaseYear;
  final String? releaseDate;
  final String? albumType;
  final String? edition;
  final String? label;
  final String? catalogNumber;
  final int createdAt;
  final int updatedAt;
}
