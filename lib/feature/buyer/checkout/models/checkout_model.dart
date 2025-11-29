class CheckoutModel {
  final String email;
  final String phone;
  final String fullName;
  final String address;
  final String apartment;
  final String city;
  final String postalCode;
  final String country;

  const CheckoutModel({
    required this.email,
    required this.phone,
    required this.fullName,
    required this.address,
    required this.apartment,
    required this.city,
    required this.postalCode,
    required this.country,
  });

  factory CheckoutModel.empty() {
    return const CheckoutModel(
      email: '',
      phone: '',
      fullName: '',
      address: '',
      apartment: '',
      city: '',
      postalCode: '',
      country: 'USA',
    );
  }

  CheckoutModel copyWith({
    String? email,
    String? phone,
    String? fullName,
    String? address,
    String? apartment,
    String? city,
    String? postalCode,
    String? country,
  }) {
    return CheckoutModel(
      email: email ?? this.email,
      phone: phone ?? this.phone,
      fullName: fullName ?? this.fullName,
      address: address ?? this.address,
      apartment: apartment ?? this.apartment,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      country: country ?? this.country,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'phone': phone,
      'fullName': fullName,
      'address': address,
      'apartment': apartment,
      'city': city,
      'postalCode': postalCode,
      'country': country,
    };
  }

  factory CheckoutModel.fromJson(Map<String, dynamic> json) {
    return CheckoutModel(
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      apartment: json['apartment']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      postalCode: json['postalCode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'USA',
    );
  }
}
