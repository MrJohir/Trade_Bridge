// class ProductModel {
//   final String id;
//   final String title;
//   final String price;
//   final String currency;
//   final double rating;
//   final String reviewCount;
//   final String description;
//   final List<String> images;
//   final bool showBestSeller;
//   final String manufacturer;
//   final double manufacturerRating;

//   const ProductModel({
//     required this.id,
//     required this.title,
//     required this.price,
//     this.currency = 'AED',
//     required this.rating,
//     required this.reviewCount,
//     required this.description,
//     required this.images,
//     this.showBestSeller = false,
//     required this.manufacturer,
//     required this.manufacturerRating,
//   });

//   factory ProductModel.fromJson(Map<String, dynamic> json) {
//     return ProductModel(
//       id: json['id']?.toString() ?? '',
//       title: json['title']?.toString() ?? '',
//       price: json['price']?.toString() ?? '',
//       currency: json['currency']?.toString() ?? 'AED',
//       rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
//       reviewCount: json['reviewCount']?.toString() ?? '',
//       description: json['description']?.toString() ?? '',
//       images:
//           (json['images'] as List<dynamic>?)
//               ?.map((e) => e.toString())
//               .toList() ??
//           [],
//       showBestSeller: json['showBestSeller'] as bool? ?? false,
//       manufacturer: json['manufacturer']?.toString() ?? '',
//       manufacturerRating:
//           (json['manufacturerRating'] as num?)?.toDouble() ?? 0.0,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'title': title,
//       'price': price,
//       'currency': currency,
//       'rating': rating,
//       'reviewCount': reviewCount,
//       'description': description,
//       'images': images,
//       'showBestSeller': showBestSeller,
//       'manufacturer': manufacturer,
//       'manufacturerRating': manufacturerRating,
//     };
//   }
// }
