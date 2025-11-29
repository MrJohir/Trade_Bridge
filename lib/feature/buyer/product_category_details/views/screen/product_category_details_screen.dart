import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/utils/app_colors.dart';
import 'package:hamdann71/core/utils/icon_path.dart';
import 'package:hamdann71/core/utils/sizer.dart';
import 'package:hamdann71/core/utils/svg-icon_helper.dart';
import 'package:hamdann71/core/common/widgets/shimmer_widgets.dart';
import 'package:hamdann71/core/common/style/textstyle.dart';
import 'package:hamdann71/core/common/common_widgets/common_search_bar.dart';
import 'package:hamdann71/feature/buyer/home_screen/views/widgets/product_card.dart';
import 'package:hamdann71/feature/buyer/product_category_details/controllers/product_category_details_controller.dart';

const List<String> _filterOptions = [
  'All',
  'Price: Low to High',
  'Price: High to Low',
  'Best Seller',
  // 'New Arrival',
  // 'Featured',
];

// const List<String> _sortOptions = [
//   'Default',
//   'Price: Low to High',
//   'Price: High to Low',
//   'Rating',
//   'Newest',
// ];

class ProductCategoryDetailsScreen extends StatelessWidget {
  const ProductCategoryDetailsScreen({super.key, required this.categoryName});

  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final controller = ProductCategoryDetailsController.instance;

    // Ensure controller fetches data once for this category. If the controller
    // already fetched via onInit, this will be a no-op.
    controller.ensureCategoryFetched(categoryName);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        title: Obx(() {
          if (controller.isSearchActive.value) {
            return CommonSearchBar(
              controller: controller.searchController,
              hintText: 'Search in $categoryName...',
              onChanged: controller.onSearchChanged,
              prefixIcon: Icons.search,
              width: 250,
              height: 45,
            );
          } else {
            return Text(categoryName);
          }
        }),
        actions: [
          Obx(
            () => GestureDetector(
              onTap: controller.toggleSearch,
              child: Container(
                padding: EdgeInsets.all(AppSizes.szR12),
                margin: EdgeInsets.only(right: AppSizes.szR16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: controller.isSearchActive.value
                    ? Icon(Icons.close, size: 20)
                    : SvgIconHelper.buildIcon(assetPath: IconPath.searchIcon),
              ),
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () => controller.refreshCurrentCategory(categoryName),
        child: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            // Only handle ScrollUpdateNotification to avoid excessive calls
            if (scrollInfo is ScrollUpdateNotification) {
              final maxScroll = scrollInfo.metrics.maxScrollExtent;
              final currentScroll = scrollInfo.metrics.pixels;

              // Check if user has scrolled near the bottom (85% of the way)
              if (maxScroll > 0 && currentScroll / maxScroll > 0.85) {
                // Only load more if there are more items and not already loading
                if (controller.hasMoreItems(categoryName) &&
                    !controller.isLoadingMore.value &&
                    !controller.isLoading) {
                  controller.loadMoreItems(categoryName);
                }
              }
            }
            return false;
          },
          child: Obx(() {
            // React to both the product list and controller.isLoading
            if (controller.isLoading) {
              return CustomScrollView(
                slivers: [
                  Obx(() {
                    if (controller.isSearchActive.value &&
                        controller.searchQuery.value.isNotEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          margin: EdgeInsets.all(AppSizes.szR16),
                          padding: EdgeInsets.all(AppSizes.szR16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppSizes.szR12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.1),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                size: 18,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Searching for "${controller.searchQuery.value}"...',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: const Color(0xFF565656),
                                  fontWeight: FontWeight.w500,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    } else {
                      return SliverToBoxAdapter(
                        child: _buildFilterSection(context, controller),
                      );
                    }
                  }),
                  SliverPadding(
                    padding: EdgeInsets.only(
                      left: AppSizes.szR16,
                      right: AppSizes.szR16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.8,
                        child: const ProductGridShimmer(),
                      ),
                    ),
                  ),
                ],
              );
            }

            final list = controller.productCategoryDetailsList;
            if (list.isEmpty) {
              return CustomScrollView(
                slivers: [
                  // Filter section or search info
                  Obx(() {
                    if (controller.isSearchActive.value &&
                        controller.searchQuery.value.isNotEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          margin: EdgeInsets.all(AppSizes.szR16),
                          padding: EdgeInsets.all(AppSizes.szR16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppSizes.szR12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.1),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search,
                                size: 18,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Search results for "${controller.searchQuery.value}"',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: const Color(0xFF565656),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '0 Items',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: const Color(0xFF565656),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    } else {
                      return SliverToBoxAdapter(
                        child: _buildFilterSection(context, controller),
                      );
                    }
                  }),
                  SliverFillRemaining(
                    child: Center(
                      child: Obx(() {
                        if (controller.isSearchActive.value &&
                            controller.searchQuery.value.isNotEmpty) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No products found for "${controller.searchQuery.value}"',
                                textAlign: TextAlign.center,
                                style: getTextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF565656),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Try searching with different keywords',
                                textAlign: TextAlign.center,
                                style: getTextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Text(
                            'No products found',
                            style: getTextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF565656),
                            ),
                          );
                        }
                      }),
                    ),
                  ),
                ],
              );
            }

            return CustomScrollView(
              slivers: [
                // Filter and Sort Section (only show when not searching)
                Obx(() {
                  if (controller.isSearchActive.value &&
                      controller.searchQuery.value.isNotEmpty) {
                    // Show search results info
                    return SliverToBoxAdapter(
                      child: Container(
                        margin: EdgeInsets.all(AppSizes.szR16),
                        padding: EdgeInsets.all(AppSizes.szR16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppSizes.szR12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.1),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              size: 18,
                              color: Colors.grey.shade600,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Search results for "${controller.searchQuery.value}"',
                              style: TextStyle(
                                fontSize: 14,
                                color: const Color(0xFF565656),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Spacer(),
                            Text(
                              '${controller.totalCategoryProduct.value} Items',
                              style: TextStyle(
                                fontSize: 14,
                                color: const Color(0xFF565656),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return SliverToBoxAdapter(
                      child: _buildFilterSection(context, controller),
                    );
                  }
                }),

                // Product Grid
                SliverPadding(
                  padding: EdgeInsets.only(
                    left: AppSizes.szR16,
                    right: AppSizes.szR16,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: 8.0,
                          mainAxisSpacing: 8.0,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product = list[index];
                      return ProductCard(
                        product: product,
                        showBestSeller:
                            ProductCategoryDetailsController
                                .instance
                                .selectedFilterValue ==
                            'Best Seller',
                      );
                    }, childCount: list.length),
                  ),
                ),

                // Loading indicator for pagination
                if (controller.hasMoreItems(categoryName))
                  SliverPadding(
                    padding: EdgeInsets.only(
                      top: AppSizes.szR8,
                      left: AppSizes.szR16,
                      right: AppSizes.szR16,
                      bottom: AppSizes.szR16,
                    ),
                    sliver: Obx(() {
                      if (controller.isLoadingMore.value) {
                        return SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.7,
                                crossAxisSpacing: 8.0,
                                mainAxisSpacing: 8.0,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => const ProductCardShimmer(),
                            childCount: 6, // Show 4 shimmer items (2 rows)
                          ),
                        );
                      }
                      return SliverToBoxAdapter(
                        child: SizedBox(height: AppSizes.szR16),
                      );
                    }),
                  ),
                SliverPadding(padding: EdgeInsets.only(top: AppSizes.szH20)),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFilterSection(
    BuildContext context,
    ProductCategoryDetailsController controller,
  ) {
    return Container(
      margin: EdgeInsets.all(AppSizes.szR16),
      padding: EdgeInsets.all(AppSizes.szR12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.szR12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sort Button
          // Expanded(
          //   child: GestureDetector(
          //     onTap: () => _showSortBottomSheet(
          //       context,
          //       ProductCategoryDetailsController.instance,
          //     ),
          //     child: Container(
          //       padding: EdgeInsets.symmetric(
          //         horizontal: AppSizes.szR12,
          //         vertical: AppSizes.szR8,
          //       ),
          //       decoration: BoxDecoration(
          //         color: const Color(0xFFEBEBEB),
          //         borderRadius: BorderRadius.circular(8),
          //       ),
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.center,
          //         children: [
          //           Icon(Icons.sort, size: 18, color: Colors.grey.shade600),
          //           SizedBox(width: 8),
          //           Text(
          //             'Sort',
          //             style: TextStyle(
          //               fontSize: 14,
          //               color: const Color(0xFF565656),
          //             ),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),

          // SizedBox(width: AppSizes.szR12),

          // Filter Button
          GestureDetector(
            onTap: () => _showFilterBottomSheet(
              context,
              ProductCategoryDetailsController.instance,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppSizes.szR12,
                vertical: AppSizes.szR8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEBEBEB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.filter_list,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Filter',
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF565656),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(width: AppSizes.szR12),

          // Items count
          Obx(
            () => Text(
              '${controller.totalCategoryProduct.value} Items',
              style: TextStyle(
                fontSize: 14,
                color: const Color(0xFF565656),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // void _showSortBottomSheet(
  //   BuildContext context,
  //   ProductCategoryDetailsController controller,
  // ) {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (ctx) {
  //       return Container(
  //         padding: EdgeInsets.all(AppSizes.szR20),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             const Text(
  //               'Sort by',
  //               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //             ),
  //             SizedBox(height: AppSizes.szR16),
  //             ...(_sortOptions.map((option) {
  //               return ListTile(
  //                 title: Text(option),
  //                 trailing: Obx(
  //                   () => controller.selectedSortValue == option
  //                       ? Icon(Icons.check, color: Theme.of(ctx).primaryColor)
  //                       : const SizedBox.shrink(),
  //                 ),
  //                 onTap: () {
  //                   controller.setSelectedSort(option);
  //                   Navigator.pop(ctx);
  //                 },
  //               );
  //             }).toList()),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  void _showFilterBottomSheet(
    BuildContext context,
    ProductCategoryDetailsController controller,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.all(AppSizes.szR20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter by',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: AppSizes.szR16),
              ...(_filterOptions.map((option) {
                return ListTile(
                  title: Text(option),
                  trailing: Obx(
                    () => controller.selectedFilterValue == option
                        ? Icon(Icons.check, color: Theme.of(ctx).primaryColor)
                        : const SizedBox.shrink(),
                  ),
                  onTap: () {
                    controller.setSelectedFilter(option);
                    Get.back();
                  },
                );
              }).toList()),
            ],
          ),
        );
      },
    );
  }
}
