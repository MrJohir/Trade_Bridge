import 'package:flutter/material.dart';

class PaymentInfoCard extends StatelessWidget {
  final String title;
  final String cardType;
  final String cardNumber;
  final String paymentStatus;
  final String transactionId;
  final String paymentDate;
  final String totalPayment;
  final Color statusColor;

  const PaymentInfoCard({
    super.key,
    required this.title,
    required this.cardType,
    required this.cardNumber,
    required this.paymentStatus,
    required this.transactionId,
    required this.paymentDate,
    required this.totalPayment,
    this.statusColor = const Color(0xFF07AD36), // default green for paid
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
          borderRadius: BorderRadius.circular(16),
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

          // Card Info
          // Row(
          //   children: [
          //     Container(
          //       width: 48,
          //       height: 48,
          //       decoration: ShapeDecoration(
          //         color: Colors.white,
          //         shape: RoundedRectangleBorder(
          //           side: const BorderSide(color: Color(0xFFE5E5E5), width: 1),
          //           borderRadius: BorderRadius.circular(8),
          //         ),
          //       ),
          //       child: Center(
          //         child: Icon(
          //           Icons.credit_card,
          //           size: 24,
          //           color: Colors.grey.shade600,
          //         ),
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Column(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       children: [
          //         Text(
          //           cardType,
          //           style: const TextStyle(
          //             color: Color(0xFF565656),
          //             fontSize: 16,
          //             fontWeight: FontWeight.w500,
          //           ),
          //         ),
          //         Text(
          //           cardNumber,
          //           style: const TextStyle(
          //             color: Color(0xFF666666),
          //             fontSize: 14,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ],
          // ),
          // const SizedBox(height: 24),

          // Payment Details
          _buildInfoRow(
            'Payment Status',
            paymentStatus,
            valueColor: statusColor,
          ),
          _buildInfoRow('TrxID', transactionId),
          _buildInfoRow('Payment Date', paymentDate),

          // Divider
          const Divider(color: Color(0xFFB3B3B3), thickness: 1),
          const SizedBox(height: 8),

          // Total Payment
          _buildInfoRow('Total Payment', totalPayment),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String key,
    String value, {
    Color valueColor = const Color(0xFF333333),
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            key,
            style: const TextStyle(
              color: Color(0xFF898989),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
