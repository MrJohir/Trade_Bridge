class ProductModel {
  final String imageUrl;
  final String title;
  final String sku;
  final String category;
  final String stock;
  final bool isActive;

  ProductModel({
    required this.imageUrl,
    required this.title,
    required this.sku,
    required this.category,
    required this.stock,
    this.isActive = true,
  });
}
