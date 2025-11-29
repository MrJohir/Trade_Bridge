import 'package:flutter/material.dart';

class ShippingInfoCard extends StatelessWidget {
  final String title;
  final String recipientName;
  final String address;
  final String carrier;
  final String trackingNumber;
  final String estimatedDelivery;

  const ShippingInfoCard({
    super.key,
    this.title = 'Shipping Information',
    required this.recipientName,
    required this.address,
    required this.carrier,
    required this.trackingNumber,
    required this.estimatedDelivery,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: ShapeDecoration(
        color: const Color(0xFFFEFEFE),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFEBEBEB), width: 1),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          // Delivery Address
          Text(
            'Delivery Address',
            style: const TextStyle(
              color: Color(0xFF565656),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            recipientName,
            style: const TextStyle(
              color: Color(0xFF565656),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            address,
            style: const TextStyle(
              color: Color(0xFF898989),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 24),

          // Shipping Details
          Text(
            'Shipping Details',
            style: const TextStyle(
              color: Color(0xFF1A1A1A),
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Carrier', carrier),
          _buildDetailRow('Tracking Number', trackingNumber),
          _buildDetailRow('Estimated Delivery', estimatedDelivery),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: const TextStyle(
              color: Color(0xFF565656),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF333333),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
