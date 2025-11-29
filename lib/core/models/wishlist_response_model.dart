/// Response model for wishlist API operations
class WishlistResponseModel {
  final bool isWishlisted;

  const WishlistResponseModel({required this.isWishlisted});

  factory WishlistResponseModel.fromJson(Map<String, dynamic> json) {
    return WishlistResponseModel(isWishlisted: json['isWishlisted'] ?? false);
  }

  Map<String, dynamic> toJson() {
    return {'isWishlisted': isWishlisted};
  }
}
