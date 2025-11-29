import 'package:flutter/material.dart';

class OrderDetailsCard extends StatelessWidget {
  final String title;
  final List<String> itemNames;
  final List<String> itemImages; // path to asset images
  final List<int> itemQuantities;
  final List<String> itemPrices;
  final String subtotal;
  final String shipping;
  final String tax;
  final String total;
  final Color totalColor;

  const OrderDetailsCard({
    super.key,
    required this.title,
    required this.itemNames,
    required this.itemImages,
    required this.itemQuantities,
    required this.itemPrices,
    required this.subtotal,
    required this.shipping,
    required this.tax,
    required this.total,
    this.totalColor = const Color(0xFF0C4651),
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
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),

          // Order Items
          Column(
            children: List.generate(itemNames.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double trailingWidth = constraints.maxWidth * 0.35;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            image: DecorationImage(
                              image: _resolveImageProvider(itemImages[index]),
                              fit: BoxFit.cover,
                              onError: (_, __) {},
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                itemNames[index],
                                style: const TextStyle(
                                  color: Color(0xFF565656),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Qty ${itemQuantities[index]}',
                                style: const TextStyle(
                                  color: Color(0xFF969696),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: trailingWidth,
                          ),
                          child: Text(
                            itemPrices[index],
                            style: const TextStyle(
                              color: Color(0xFF565656),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            }),
          ),

          // Divider
          Container(height: 1, color: const Color(0xFFE5E5E5)),
          const SizedBox(height: 12),

          // Summary
          _buildSummaryRow('Subtotal', subtotal),
          _buildSummaryRow('Shipping (standard)', shipping),
          _buildSummaryRow('TAX', tax),
          _buildSummaryRow(
            'Total',
            total,
            valueColor: totalColor,
            keyStyleColor: const Color(0xFF333333),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String key,
    String value, {
    Color valueColor = const Color(0xFF565656),
    Color keyStyleColor = const Color(0xFF898989),
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: TextStyle(
              color: keyStyleColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  ImageProvider _resolveImageProvider(String path) {
    const String fallbackAsset = 'assets/images/placeholder.png';

    if (path.trim().isNotEmpty) {
      final normalized = path.trim();
      if (normalized.startsWith('http')) {
        return NetworkImage(normalized);
      }
      return AssetImage(normalized);
    }
    return const AssetImage(fallbackAsset);
  }
}
