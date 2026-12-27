class CategoryEntity {
  final int id;
  final String name;
  final String? photo;

  /// Opened only with a rewarded ad, for a limited time (see `app/unlocks`).
  final bool needsUnlock;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.photo,
    this.needsUnlock = false,
  });

  CategoryEntity copyWith({
    int? id,
    String? name,
    String? photo,
    bool? needsUnlock,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      photo: photo ?? this.photo,
      needsUnlock: needsUnlock ?? this.needsUnlock,
    );
  }
}
