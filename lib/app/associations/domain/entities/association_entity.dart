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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssociationEntity &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
