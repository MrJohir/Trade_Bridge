import 'dart:convert';

class BuyerNotificationModel {
  final String? id;
  final String? userId;
  final String? title;
  final String? body;
  final String? userProfile;
  final DateTime? timestamp;
  final bool? isRead;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  BuyerNotificationModel({
    this.id,
    this.userId,
    this.title,
    this.body,
    this.userProfile,
    this.timestamp,
    this.isRead,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  /// Factory constructor to create from JSON
  factory BuyerNotificationModel.fromJson(Map<String, dynamic> json) {
    return BuyerNotificationModel(
      id: json['_id'] as String?,
      userId: json['userId'] as String?,
      title: json['title'] as String?,
      body: json['body'] as String?,
      userProfile: json['userProfile'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'])
          : null,
      isRead: json['isRead'] as bool?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      v: json['__v'] as int?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'userProfile': userProfile,
      'timestamp': timestamp?.toIso8601String(),
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      '__v': v,
    };
  }

  /// Optional helper: from JSON string
  static BuyerNotificationModel fromJsonString(String jsonString) =>
      BuyerNotificationModel.fromJson(json.decode(jsonString));

  /// Optional helper: to JSON string
  String toJsonString() => json.encode(toJson());
}
