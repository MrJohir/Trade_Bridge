import 'package:hamdann71/core/utils/image_path.dart';

class HomeProductCategoryModel {
  final String id;
  final String icon;
  final String name;

  HomeProductCategoryModel({
    required this.id,
    required this.icon,
    required this.name,
  });

  factory HomeProductCategoryModel.fromJson(Map<String, dynamic> json) {
    return HomeProductCategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'icon': icon};
  }

  static List<HomeProductCategoryModel> getDefaultCategories() {
    return [
      HomeProductCategoryModel(
        id: "1",
        icon: ImagePath.yellowHoodiePng,
        name: 'Fashion',
      ),
      HomeProductCategoryModel(
        id: "2",
        icon: ImagePath.beautyMakeupPng,
        name: 'Beauty',
      ),
      HomeProductCategoryModel(id: "3", icon: ImagePath.foodPng, name: 'Food'),
      HomeProductCategoryModel(
        id: "4",
        icon: ImagePath.perfumePng,
        name: 'Perfume',
      ),
    ];
  }
}
