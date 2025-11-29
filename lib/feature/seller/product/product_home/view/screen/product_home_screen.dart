import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/common/common_widgets/common_appbar.dart';
import 'package:hamdann71/core/common/common_widgets/common_button.dart';
import 'package:hamdann71/core/common/common_widgets/common_search_bar.dart';
import 'package:hamdann71/core/common/common_widgets/seller_common_dashboard_card.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/feature/seller/product/add_product/view/screen/add_product.dart';
import 'package:hamdann71/feature/seller/product/product_details/view/screens/seller_product_detail_screen.dart';
import 'package:hamdann71/feature/seller/product/product_home/controller/product_states_controller.dart';
import 'package:hamdann71/feature/seller/product/product_home/controller/seller_product_controller.dart';
import 'package:hamdann71/feature/seller/product/product_home/view/widgets/seller_product_page_card.dart';
import 'package:shimmer/shimmer.dart';

class ProductHomeScreen extends StatefulWidget {
  const ProductHomeScreen({super.key});

  @override
  State<ProductHomeScreen> createState() => _ProductHomeScreenState();
}

class _ProductHomeScreenState extends State<ProductHomeScreen> {
  final ProductStatsController stats = Get.put(ProductStatsController());
  final SellerProductController productController = Get.put(
    SellerProductController(),
  );
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: productController.searchQuery.value,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(top: 50.h, left: 15.w, right: 15.w),
        child: Column(
          children: [
            CommonAppbar(title: "Products", showBackButton: false),
            10.verticalSpace,
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await Future.wait([
                    productController.fetchSellerProducts(),
                    stats.fetchProductStats(),
                  ]);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Column(
                    children: [
                      10.verticalSpace,
                      Row(
                        children: [
                          Obx(() {
                            final data = stats.stats.value;
                            return SellerCommonDashboardCard(
                              title: 'Total Products',
                              count: data == null
                                  ? '0'
                                  : data.totalProducts.toString(),
                              assetPath: IconPath.totalProduct,
                              cncolor: Colors.white,
                              countcolor: AppColors.purple2A,
                            );
                          }),
                          15.horizontalSpace,
                          Obx(() {
                            final data = stats.stats.value;
                            return SellerCommonDashboardCard(
                              title: 'Total Variations',
                              count: data == null
                                  ? '0'
                                  : data.totalVariations.toString(),
                              assetPath: IconPath.totalvrient,
                              cncolor: Colors.white,
                              countcolor: AppColors.orange00,
                            );
                          }),
                        ],
                      ),
                      15.verticalSpace,
                      Row(
                        children: [
                          Obx(() {
                            final data = stats.stats.value;
                            return SellerCommonDashboardCard(
                              title: 'Active Products',
                              count: data == null
                                  ? '0'
                                  : data.activeProducts.toString(),
                              assetPath: IconPath.activeProduct,
                              cncolor: Colors.white,
                              countcolor: AppColors.blueDE,
                            );
                          }),
                          15.horizontalSpace,
                          Obx(() {
                            final data = stats.stats.value;
                            return SellerCommonDashboardCard(
                              title: 'Out of Stock',
                              count: data == null
                                  ? '0'
                                  : data.outOfStock.toString(),
                              assetPath: IconPath.outofstockProduct,
                              cncolor: Colors.white,
                              countcolor: AppColors.red2A,
                            );
                          }),
                        ],
                      ),
                      15.verticalSpace,

                      // add product option
                      CommonButton(
                        icon: Icons.add,
                        text: 'Add Product',
                        onTap: () {
                          Get.to(() => AddProductScreen());
                        },
                      ),
                      20.verticalSpace,
                      CommonSearchBar(
                        controller: _searchController,
                        prefixIcon: Icons.search,
                        onChanged: productController.updateSearchQuery,
                        hintText: 'Search products',
                      ),
                      20.verticalSpace,
                      Obx(() {
                        if (productController.isLoading.value &&
                            productController.products.isEmpty) {
                          return const _ProductListShimmer();
                        }

                        if (productController.errorMessage.value.isNotEmpty &&
                            productController.products.isEmpty) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: AppColors.red2A,
                                  size: 40.r,
                                ),
                                12.verticalSpace,
                                Text(
                                  productController.errorMessage.value,
                                  textAlign: TextAlign.center,
                                  style: getTextStyle(
                                    color: AppColors.gray66,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                12.verticalSpace,
                                CommonButton(
                                  text: 'Retry',
                                  onTap: productController.fetchSellerProducts,
                                ),
                              ],
                            ),
                          );
                        }

                        if (productController.products.isEmpty) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.h),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  color: AppColors.gray8E,
                                  size: 50.r,
                                ),
                                12.verticalSpace,
                                Text(
                                  'No products yet. Add your first product to get started!',
                                  textAlign: TextAlign.center,
                                  style: getTextStyle(
                                    color: AppColors.gray66,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: productController.products
                              .map(
                                (product) => Padding(
                                  padding: const EdgeInsets.only(bottom: 15),
                                  child: SellerProductPageCard(
                                    imageUrl: product.primaryImage,
                                    title: product.name,
                                    sku: product.sku,
                                    status: product.statusLabel,
                                    statusColor: _statusColor(
                                      product.statusLabel,
                                    ),
                                    category: product.category,
                                    stock: product.stock,
                                    stockProgress: _stockProgress(
                                      product.stock,
                                    ),
                                    onTap: () => Get.to(
                                      () => SellerProductDetailScreen(
                                        productId: product.id,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }),
                      100.verticalSpace,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'active':
      return AppColors.green81;
    case 'inactive':
    case 'draft':
      return AppColors.gray66;
    case 'out of stock':
      return AppColors.red2A;
    default:
      return AppColors.blueDE;
  }
}

double _stockProgress(int stock) {
  if (stock <= 0) return 0;
  final ratio = stock / 100;
  if (ratio > 1) return 1;
  return ratio;
}

class _ProductListShimmer extends StatelessWidget {
  const _ProductListShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(children: List.generate(4, (_) => const _ShimmerCard()));
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(12.r),
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 40.h,
                    width: 40.w,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 16.h,
                          width: double.infinity,
                          color: Colors.grey.shade300,
                        ),
                        8.verticalSpace,
                        Container(
                          height: 14.h,
                          width: 120.w,
                          color: Colors.grey.shade300,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 28.h,
                    width: 80.w,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(13.5.r),
                    ),
                  ),
                ],
              ),
              16.verticalSpace,
              Container(height: 14.h, width: 80.w, color: Colors.grey.shade300),
              12.verticalSpace,
              Container(
                height: 10.h,
                width: double.infinity,
                color: Colors.grey.shade300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
