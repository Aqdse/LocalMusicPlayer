class TagRecord {
  const TagRecord({
    required this.tagId,
    required this.name,
    required this.normalizedName,
    required this.color,
    required this.createdAt,
    required this.updatedAt,
  });

  final String tagId;
  final String name;
  final String normalizedName;
  final String? color;
  final int createdAt;
  final int updatedAt;
}
