import 'package:flutter/material.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/feature/seller/product/product_details/model/seller_product_detail_model.dart';

class ProductAttributesSection extends StatelessWidget {
  const ProductAttributesSection({super.key, required this.product});

  final SellerProductDetailModel product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.availableSizes.isNotEmpty) ...[
          Text(
            'Available Sizes',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF484848),
            ),
          ),
          SizedBox(height: AppSizes.szH12),
          Wrap(
            spacing: AppSizes.szW12,
            runSpacing: AppSizes.szH12,
            children: product.availableSizes
                .map((value) => _AttributeChip(label: value))
                .toList(),
          ),
          SizedBox(height: AppSizes.szH24),
        ],
        if (product.availableColors.isNotEmpty) ...[
          Text(
            'Available Colors',
            style: getTextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF484848),
            ),
          ),
          SizedBox(height: AppSizes.szH12),
          Wrap(
            spacing: AppSizes.szW12,
            runSpacing: AppSizes.szH12,
            children: product.availableColors
                .map((hex) => _ColorChip(colorHex: hex))
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _AttributeChip extends StatelessWidget {
  const _AttributeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.szW16,
        vertical: AppSizes.szH10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFEFEFE),
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF484848),
        ),
      ),
    );
  }
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({required this.colorHex});

  final String colorHex;

  @override
  Widget build(BuildContext context) {
    final Color? color = _parseColor(colorHex);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.szW30,
          height: AppSizes.szW30,
          decoration: BoxDecoration(
            color: color ?? Colors.grey.shade400,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
          ),
        ),
        SizedBox(width: AppSizes.szW4),
      ],
    );
  }

  Color? _parseColor(String hex) {
    if (hex.isEmpty) return null;
    var value = hex.replaceAll('#', '').trim();
    if (value.length == 6) value = 'FF$value';
    if (value.length != 8) return null;

    try {
      return Color(int.parse(value, radix: 16));
    } catch (_) {
      return null;
    }
  }
}
