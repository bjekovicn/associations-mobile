class AssociationEntity {
  final int id;
  final String name;
  final String categoryName;
  final String? description;

  AssociationEntity({
    required this.id,
    required this.name,
    required this.categoryName,
    this.description,
  });
}
