class CategoryEntity {
  final int id;
  final String name;
  final String? photo;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.photo,
  });

  CategoryEntity copyWith({
    int? id,
    String? name,
    String? photo,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      photo: photo ?? this.photo,
    );
  }
}
