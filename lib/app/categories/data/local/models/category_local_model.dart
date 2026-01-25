import 'package:objectbox/objectbox.dart';

@Entity()
class CategoryLocalModel {
  @Id()
  int objectBoxId = 0;

  @Index()
  int id;

  String name;
  String? photo;

  CategoryLocalModel({
    required this.id,
    required this.name,
    this.photo,
  });
}
