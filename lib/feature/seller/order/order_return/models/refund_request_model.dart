class RefundRequestModel {
  final String id;
  final String orderId;
  final String refundReason;
  final String describeIssue;
  final List<String> productImages;
  final String preferredResolution;
  final bool? isAccepted;
  final bool? isRejected;
  final String? rejectionReason;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RefundRequestModel({
    required this.id,
    required this.orderId,
    required this.refundReason,
    required this.describeIssue,
    required this.productImages,
    required this.preferredResolution,
    this.isAccepted,
    this.isRejected,
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
  });

  factory RefundRequestModel.fromJson(Map<String, dynamic> json) {
    return RefundRequestModel(
      id: json['_id']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      refundReason: json['refundReason']?.toString() ?? '',
      describeIssue: json['describeIssue']?.toString() ??
          json['describe_issue']?.toString() ??
          '',
      productImages: (json['productImage'] as List<dynamic>? ?? [])
          .map((image) => image.toString())
          .toList(),
      preferredResolution:
          json['preferredResolution']?.toString() ?? '',
      isAccepted: json['isAccepted'] is bool
          ? json['isAccepted'] as bool
          : (json['isAccepted']?.toString().toLowerCase() == 'true'
              ? true
              : json['isAccepted']?.toString().toLowerCase() == 'false'
                  ? false
                  : null),
      isRejected: json['isRejected'] is bool
          ? json['isRejected'] as bool
          : (json['isRejected']?.toString().toLowerCase() == 'true'
              ? true
              : json['isRejected']?.toString().toLowerCase() == 'false'
                  ? false
                  : null),
      rejectionReason: json['rejectionReason']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
