import 'package:objectbox/objectbox.dart';

@Entity()
class CategoryLocalModel {
  @Id()
  int id;

  String name;
  String? photo;

  CategoryLocalModel({
    this.id = 0,
    required this.name,
    this.photo,
  });
}
