import 'package:flutter_test/flutter_test.dart';
import 'package:hamdann71/feature/buyer/home_screen/models/home_product_category_model.dart';

void main() {
  group('HomeProductCategoryModel Tests', () {
    test('should create a category model with correct properties', () {
      final category = HomeProductCategoryModel(
        id: '1',
        name: 'Fashion',
        icon: 'assets/images/fashion.png',
      );

      expect(category.id, '1');
      expect(category.name, 'Fashion');
      expect(category.icon, 'assets/images/fashion.png');
    });

    test('should return default categories list', () {
      final categories = HomeProductCategoryModel.getDefaultCategories();

      expect(categories.length, 5);
      expect(categories[0].name, 'Fashion');
      expect(categories[1].name, 'Beauty');
      expect(categories[2].name, 'Food');
      expect(categories[3].name, 'Perfume');
      expect(categories[4].name, 'Electronics');
    });

    test('should convert to and from JSON correctly', () {
      final category = HomeProductCategoryModel(
        id: '1',
        name: 'Fashion',
        icon: 'assets/images/fashion.png',
      );

      final json = category.toJson();
      final fromJson = HomeProductCategoryModel.fromJson(json);

      expect(fromJson.id, category.id);
      expect(fromJson.name, category.name);
      expect(fromJson.icon, category.icon);
    });
  });
}
