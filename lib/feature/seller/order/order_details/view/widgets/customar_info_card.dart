import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/image_path.dart';

class CustomerInfoCard extends StatelessWidget {
  final String title;
  final String avatarUrl;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String address;
  final String customerSince;
  final String ordersCount;
  final String totalSpends;

  const CustomerInfoCard({
    super.key,
    this.title = 'Customer Information',
    required this.avatarUrl,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    required this.customerSince,
    required this.ordersCount,
    required this.totalSpends,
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
            style: getTextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),

          // Avatar + Name + Username
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFE5E5E5),
                child: ClipOval(
                  child: avatarUrl.isNotEmpty
                      ? Image.network(
                          avatarUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              ImagePath.placeholder,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            );
                          },
                        )
                      : Image.asset(
                          ImagePath.placeholder,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: getTextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1A1A1A),
                      height: 1.3,
                    ),
                  ),
                  Text(
                    username,
                    style: getTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF666666),
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Contact Info
          _infoRow(Icons.email, email),
          const SizedBox(height: 8),
          _infoRow(Icons.phone, phone),
          const SizedBox(height: 8),
          _infoRow(Icons.location_on, address),
          const SizedBox(height: 16),

          // Divider
          Container(
            width: double.infinity,
            height: 1,
            color: const Color(0xFFE5E5E5),
          ),
          const SizedBox(height: 16),

          // Customer Stats
          _statRow('Customer Since', customerSince),
          _statRow('Orders', ordersCount),
          _statRow('Spends', totalSpends),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 24, color: const Color(0xFF565656)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF565656),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF565656),
              height: 1.5,
            ),
          ),
          Text(
            value,
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF333333),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
