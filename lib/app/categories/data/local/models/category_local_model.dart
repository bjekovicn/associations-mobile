import 'package:objectbox/objectbox.dart';

@Entity()
class CategoryLocalModel {
  @Id()
  int objectBoxId = 0;

  @Index()
  int businessId;

  String name;
  String? photo;

  CategoryLocalModel({
    required this.businessId,
    required this.name,
    this.photo,
  });
}
