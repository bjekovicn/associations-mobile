class CategoryEntity {
  final int id;
  final String name;
  final String? photo;
  bool isSelected;

  CategoryEntity({
    required this.id,
    required this.name,
    required this.photo,
    this.isSelected = false,
  });

  CategoryEntity copyWith({
    int? id,
    String? name,
    String? photo,
    bool? isSelected,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      photo: photo ?? this.photo,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
