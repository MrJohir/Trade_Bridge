class AddProductCategoryModel {
  final String id;
  final String name;
  final String? image;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AddProductCategoryModel({
    required this.id,
    required this.name,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  factory AddProductCategoryModel.fromJson(Map<String, dynamic> json) {
    final String id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final String name = json['name']?.toString() ?? '';

    return AddProductCategoryModel(
      id: id,
      name: name,
      image: json['image']?.toString(),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}
