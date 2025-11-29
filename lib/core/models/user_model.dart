class Address {
  final String state;
  final String city;
  final String zip;
  final String streetAddress;

  Address({
    required this.state,
    required this.city,
    required this.zip,
    required this.streetAddress,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    state: json['state'] ?? '',
    city: json['city'] ?? '',
    zip: json['zip']?.toString() ?? '',
    streetAddress: json['streetAddress'] ?? '',
  );
}

class PaymentMethod {
  final String method;
  final dynamic cardNumber;
  final String expiryDate;
  final dynamic cvv;
  final bool isDefault;

  PaymentMethod({
    required this.method,
    this.cardNumber,
    required this.expiryDate,
    this.cvv,
    required this.isDefault,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    method: json['method'] ?? '',
    cardNumber: json['cardNumber'],
    expiryDate: json['expiryDate'] ?? '',
    cvv: json['cvv'],
    isDefault: json['isDefault'] ?? false,
  );
}

class BusinessInfo {
  final String businessName;
  final String businessType;
  final String businessDescription;
  final String country;
  final String phoneNumber;
  final String businessLogo;

  BusinessInfo({
    required this.businessName,
    required this.businessType,
    required this.businessDescription,
    required this.country,
    required this.phoneNumber,
    required this.businessLogo,
  });

  factory BusinessInfo.fromJson(Map<String, dynamic> json) => BusinessInfo(
    businessName: json['businessName'] ?? '',
    businessType: json['businessType'] ?? '',
    businessDescription: json['businessDescription'] ?? '',
    country: json['country'] ?? '',
    phoneNumber: json['phoneNumber'] ?? '',
    businessLogo: json['businessLogo'] ?? '',
  );
}

class UserModel {
  final String id;
  final String role;
  final String name;
  final String email;
  final String profileImage;
  final String businessLogo;
  final bool isPaidPlan;
  final int productAddedPowerQuantity;
  final String subscriptionPlan;
  final String checkoutSecretKey;
  final String checkoutProcessingChannelId;
  final String stripeAccountId;
  final Address? address;
  final List<PaymentMethod> paymentMethods;
  final BusinessInfo? businessInfo;

  UserModel({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    required this.profileImage,
    required this.businessLogo,
    required this.isPaidPlan,
    required this.productAddedPowerQuantity,
    required this.subscriptionPlan,
    required this.checkoutSecretKey,
    required this.checkoutProcessingChannelId,
    required this.stripeAccountId,
    this.address,
    required this.paymentMethods,
    this.businessInfo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['_id'] ?? '',
    role: json['role'] ?? '',
    name: json['name'] ?? '',
    email: json['email'] ?? '',
    profileImage: json['profileImage'] ?? '',
    businessLogo: json['businessLogo'] ?? '',
    isPaidPlan: json['isPaidPlan'] ?? false,
    productAddedPowerQuantity:
        int.tryParse(json['productAddedPowerQuantity']?.toString() ?? '') ?? 0,
    subscriptionPlan:
        (json['subscriptionPlan'] ?? json['subscribtionPlan'] ?? '').toString(),
    checkoutSecretKey: json['checkoutSecretKey']?.toString() ?? '',
    checkoutProcessingChannelId:
        json['checkoutProcessingChannelId']?.toString() ?? '',
  stripeAccountId: json['stripeAccountId']?.toString() ?? '',
    address: json['address'] != null ? Address.fromJson(json['address']) : null,
    paymentMethods: json['paymentMethods'] is List
        ? List<PaymentMethod>.from(
            (json['paymentMethods'] as List).map(
              (e) => PaymentMethod.fromJson(e),
            ),
          )
        : [],
    businessInfo: json['businessInfo'] != null
        ? BusinessInfo.fromJson(json['businessInfo'])
        : null,
  );
}
