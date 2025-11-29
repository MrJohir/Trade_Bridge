import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';

class ProductCategoryDetailsController extends GetxController {
  static ProductCategoryDetailsController get instance => Get.find();

  final RxBool _isLoading = false.obs;
  bool get isLoading => _isLoading.value;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  // Store current category name to avoid dependency on route parameters
  String _currentCategoryName = '';
  String get currentCategoryName => _currentCategoryName;

  final RxList<ProductModel> _productCategoryDetailsList = <ProductModel>[].obs;
  List<ProductModel> get productCategoryDetailsList =>
      _productCategoryDetailsList;

  // Simple pagination tracking
  int _currentPage = 1;
  bool _hasMoreItems = true;
  String _currentFilterOption = '';

  static const int _pageLimit = 10;

  RxInt totalCategoryProduct = 0.obs;
  RxBool isLoadingMore = false.obs;

  // UI state for filter and sort (exposed as reactive values so views can listen)
  final RxString selectedFilter = 'All'.obs;
  final RxString selectedSort = 'Default'.obs;

  // Search functionality
  final RxBool isSearchActive = false.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  String get selectedFilterValue => selectedFilter.value;
  String get selectedSortValue => selectedSort.value;

  // Pagination getters
  bool hasMoreItems(String categoryName) {
    return _hasMoreItems;
  }

  int getCurrentPage(String categoryName) {
    return _currentPage;
  }

  /// Maps UI filter options to API parameters
  String _getApiFilterValue(String uiFilter) {
    switch (uiFilter) {
      case 'Price: High to Low':
        return 'high-to-low';
      case 'Price: Low to High':
        return 'low-to-high';
      case 'Best Seller':
        return 'best-selling';
      default:
        return '';
    }
  }

  void setSelectedFilter(String value) {
    AppLoggerHelper.debug('Filter selected: $value');
    AppLoggerHelper.debug('Current category: $_currentCategoryName');

    selectedFilter.value = value;
    if (_currentCategoryName.isNotEmpty) {
      // Reset pagination for new filter
      _currentPage = 1;
      _hasMoreItems = true;
      _currentFilterOption = value == 'All' ? '' : _getApiFilterValue(value);

      if (value == 'All') {
        AppLoggerHelper.debug(
          'Fetching all products for category: $_currentCategoryName',
        );
        fetchCategoryDetails(_currentCategoryName);
      } else {
        // Apply filter by calling API
        final apiFilterValue = _getApiFilterValue(value);
        AppLoggerHelper.debug(
          'UI Filter: $value -> API Filter: $apiFilterValue',
        );
        if (apiFilterValue.isNotEmpty) {
          AppLoggerHelper.debug(
            'Calling getFilteredProducts with category: $_currentCategoryName, filter: $apiFilterValue',
          );
          getFilteredProducts(_currentCategoryName, apiFilterValue);
        } else {
          AppLoggerHelper.error('Empty API filter value for UI filter: $value');
        }
      }
    } else {
      AppLoggerHelper.error('Current category name is empty!');
    }
  }

  void setSelectedSort(String value) {
    selectedSort.value = value;
    // Sort functionality can be implemented here if needed
    AppLoggerHelper.info('Sort option changed to: $value');
  }

  /// Toggle search mode
  void toggleSearch() {
    isSearchActive.value = !isSearchActive.value;
    if (!isSearchActive.value) {
      // Clear search and reset to normal view
      searchController.clear();
      searchQuery.value = '';
      if (_currentCategoryName.isNotEmpty) {
        // Reset to current filter or all products
        if (selectedFilterValue == 'All') {
          fetchCategoryDetails(_currentCategoryName);
        } else {
          setSelectedFilter(selectedFilterValue);
        }
      }
    }
    AppLoggerHelper.info('Search mode toggled: ${isSearchActive.value}');
  }

  /// Handle search query changes
  void onSearchChanged(String query) {
    searchQuery.value = query;
    if (query.trim().isEmpty) {
      // If search is cleared, show all products based on current filter
      if (_currentCategoryName.isNotEmpty) {
        if (selectedFilterValue == 'All') {
          fetchCategoryDetails(_currentCategoryName);
        } else {
          setSelectedFilter(selectedFilterValue);
        }
      }
    } else {
      // Perform search
      searchProducts(_currentCategoryName, query.trim());
    }
  }

  /// Search products with the given query
  Future<void> searchProducts(
    String categoryName,
    String query, {
    bool showLoading = true,
    int? page,
    bool isLoadMore = false,
  }) async {
    if (query.trim().isEmpty) return;

    try {
      if (isLoadMore) {
        isLoadingMore.value = true;
      } else {
        _isLoading.value = true;
      }

      if (showLoading && !isLoadMore) {
        // EasyLoading.show(status: 'Searching...');
      }

      final currentPage = page ?? 1;

      AppLoggerHelper.info(
        'Searching products for: $categoryName, query: $query, page: $currentPage',
      );

      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.getSearchProductsUrl(categoryName),
        queryParams: {
          'page': currentPage.toString(),
          'limit': _pageLimit.toString(),
          'search': query,
        },
      );

      if (response.isSuccess) {
        final rawData = response.responseData['data'];
        AppLoggerHelper.debug(
          'Search API - Raw data type: ${rawData.runtimeType}',
        );

        List<ProductModel> items = [];

        // Handle different API shapes safely
        if (rawData is List) {
          AppLoggerHelper.debug(
            'Search API - Processing as List with ${rawData.length} items',
          );
          items = rawData
              .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList()
              .reversed
              .toList();

          if (!isLoadMore) {
            totalCategoryProduct.value = items.length;
          }
        } else if (rawData is Map) {
          AppLoggerHelper.debug(
            'Search API - Processing as Map - looking for products key',
          );

          final dynamic totalVal = rawData['totalCategoryProduct'];
          if (totalVal is int) {
            totalCategoryProduct.value = totalVal;
          } else if (totalVal is String) {
            final parsed = int.tryParse(totalVal) ?? 0;
            totalCategoryProduct.value = parsed;
          }

          final dynamic productsVal = rawData['products'];
          AppLoggerHelper.debug(
            'Search API - Products value type: ${productsVal.runtimeType}',
          );

          if (productsVal is List) {
            items = productsVal
                .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
                .toList()
                .reversed
                .toList();

            AppLoggerHelper.debug(
              'Search API - Successfully processed ${items.length} items from products array',
            );

            if (totalCategoryProduct.value == 0) {
              totalCategoryProduct.value = items.length;
            }
          } else {
            AppLoggerHelper.debug(
              'Unexpected "data.products" shape for search in category $categoryName: ${productsVal.runtimeType}',
            );
          }
        } else {
          AppLoggerHelper.debug(
            'Unexpected "data" type for search: ${rawData.runtimeType}',
          );
          totalCategoryProduct.value = 0;
        }

        // Update pagination tracking
        _currentPage = currentPage;
        _hasMoreItems = items.length >= _pageLimit;

        AppLoggerHelper.debug(
          'Search API - Before updating UI - Current list length: ${_productCategoryDetailsList.length}',
        );
        AppLoggerHelper.debug(
          'Search API - New items to add/replace: ${items.length}',
        );

        // Update product list (append for load more, replace for new search)
        if (isLoadMore) {
          _productCategoryDetailsList.addAll(items);
          AppLoggerHelper.debug(
            'Search API - Added items to existing list. New total: ${_productCategoryDetailsList.length}',
          );
        } else {
          _productCategoryDetailsList.clear();
          _productCategoryDetailsList.assignAll(items);
          AppLoggerHelper.debug(
            'Search API - Replaced list with new items. New total: ${_productCategoryDetailsList.length}',
          );
        }

        AppLoggerHelper.info(
          'Successfully searched ${items.length} products for: $categoryName with query: $query (page: $currentPage, hasMore: $_hasMoreItems)',
        );

        if (showLoading && !isLoadMore) {
          EasyLoading.dismiss();
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error('Failed to search products: $_errorMessage');
        if (showLoading && !isLoadMore) {
          EasyLoading.showError(_errorMessage);
        }
      }
    } catch (error) {
      _errorMessage = 'Failed to search products';
      AppLoggerHelper.error('SearchProducts error', error);
      if (showLoading && !isLoadMore) {
        EasyLoading.showError(_errorMessage);
      }
    } finally {
      if (isLoadMore) {
        isLoadingMore.value = false;
      } else {
        _isLoading.value = false;
      }
    }
  }

  @override
  void onInit() {
    super.onInit();
    AppLoggerHelper.info('ProductCategoryDetailsController initialized');
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Ensures we fetch category details for a given category name.
  void ensureCategoryFetched(String categoryName) {
    AppLoggerHelper.debug(
      'ensureCategoryFetched called with category: $categoryName',
    );
    _currentCategoryName = categoryName; // Store current category
    AppLoggerHelper.debug(
      'Current category name set to: $_currentCategoryName',
    );

    // Reset pagination
    _currentPage = 1;
    _hasMoreItems = true;
    _currentFilterOption = '';

    // Always fetch fresh data from API
    fetchCategoryDetails(categoryName);
  }

  /// Refresh data for current category
  Future<void> refreshCurrentCategory(String categoryName) async {
    AppLoggerHelper.info('Refreshing category: $categoryName');

    // Reset pagination
    _currentPage = 1;
    _hasMoreItems = true;

    // Reset filter to 'All' and fetch fresh data
    selectedFilter.value = 'All';
    _currentFilterOption = '';

    await fetchCategoryDetails(categoryName);
  }

  /// Load more items for pagination
  Future<void> loadMoreItems(String categoryName) async {
    if (!hasMoreItems(categoryName) || isLoadingMore.value) return;

    _currentPage += 1; // Increment page for next batch

    if (searchQuery.value.isNotEmpty) {
      // Load more search results
      await searchProducts(
        categoryName,
        searchQuery.value,
        showLoading: false,
        page: _currentPage,
        isLoadMore: true,
      );
    } else if (_currentFilterOption.isNotEmpty) {
      // Load more filtered products
      await getFilteredProducts(
        categoryName,
        _currentFilterOption,
        showLoading: false,
        page: _currentPage,
        isLoadMore: true,
      );
    } else {
      // Load more regular products
      await fetchCategoryDetails(
        categoryName,
        showLoading: false,
        page: _currentPage,
        isLoadMore: true,
      );
    }
  }

  Future<void> fetchCategoryDetails(
    String categoryName, {
    bool showLoading = true,
    int? page,
    bool isLoadMore = false,
  }) async {
    try {
      if (isLoadMore) {
        isLoadingMore.value = true;
      } else {
        _isLoading.value = true;
      }

      if (showLoading && !isLoadMore) {
        // EasyLoading.show(status: 'Loading...');
      }

      final currentPage = page ?? _currentPage;

      AppLoggerHelper.info(
        'Fetching category details for: $categoryName, page: $currentPage',
      );

      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.productCategoryDetailsUrl(categoryName),
        queryParams: {
          'page': currentPage.toString(),
          'limit': _pageLimit.toString(),
        },
      );

      if (response.isSuccess) {
        final rawData = response.responseData['data'];
        AppLoggerHelper.debug(
          'Regular API - Raw data type: ${rawData.runtimeType}',
        );

        List<ProductModel> items = [];

        // Handle different API shapes safely
        if (rawData is List) {
          AppLoggerHelper.debug(
            'Regular API - Processing as List with ${rawData.length} items',
          );
          // rawData is directly the list of products
          items = rawData
              .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList()
              .reversed
              .toList();

          // If API didn't provide an explicit total, derive from list length
          if (!isLoadMore) {
            totalCategoryProduct.value = items.length;
          }
        } else if (rawData is Map) {
          AppLoggerHelper.debug(
            'Regular API - Processing as Map - looking for products key',
          );
          // API shape (example from Postman):
          // data: { products: [...], totalCategoryProduct: 27, ... }
          // Read explicit total first
          final dynamic totalVal = rawData['totalCategoryProduct'];
          if (totalVal is int) {
            totalCategoryProduct.value = totalVal;
          } else if (totalVal is String) {
            final parsed = int.tryParse(totalVal) ?? 0;
            totalCategoryProduct.value = parsed;
          }

          // Prefer the explicit 'products' key when present
          final dynamic productsVal = rawData['products'];
          AppLoggerHelper.debug(
            'Regular API - Products value type: ${productsVal.runtimeType}',
          );
          AppLoggerHelper.debug(
            'Regular API - Products value length: ${productsVal is List ? productsVal.length : 'Not a list'}',
          );

          if (productsVal is List) {
            items = productsVal
                .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
                .toList()
                .reversed
                .toList();

            AppLoggerHelper.debug(
              'Regular API - Successfully processed ${items.length} items from products array',
            );

            // If explicit total wasn't provided, fall back to the list length
            if (totalCategoryProduct.value == 0) {
              totalCategoryProduct.value = items.length;
            }
          } else {
            AppLoggerHelper.debug(
              'Unexpected "data.products" shape for category $categoryName: ${productsVal.runtimeType}',
            );
          }
        } else {
          AppLoggerHelper.debug(
            'Unexpected "data" type: ${rawData.runtimeType}',
          );
          totalCategoryProduct.value = 0;
        }

        // Update pagination tracking
        _currentPage = currentPage;
        _hasMoreItems =
            items.length >= _pageLimit; // Has more if we got full page

        AppLoggerHelper.debug(
          'Regular API - Before updating UI - Current list length: ${_productCategoryDetailsList.length}',
        );
        AppLoggerHelper.debug(
          'Regular API - New items to add/replace: ${items.length}',
        );

        // Update product list (append for load more, replace for refresh)
        if (isLoadMore) {
          _productCategoryDetailsList.addAll(items);
          AppLoggerHelper.debug(
            'Regular API - Added items to existing list. New total: ${_productCategoryDetailsList.length}',
          );
        } else {
          _productCategoryDetailsList.clear();
          _productCategoryDetailsList.assignAll(items);
          AppLoggerHelper.debug(
            'Regular API - Replaced list with new items. New total: ${_productCategoryDetailsList.length}',
          );
        }

        AppLoggerHelper.info(
          'Successfully fetched ${items.length} products for category: $categoryName (page: $currentPage, hasMore: $_hasMoreItems)',
        );

        if (showLoading && !isLoadMore) {
          EasyLoading.dismiss();
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch category details: $_errorMessage',
        );
        if (showLoading && !isLoadMore) {
          EasyLoading.showError(_errorMessage);
        }
      }
    } catch (error) {
      _errorMessage = 'Failed to load category details';
      AppLoggerHelper.error('FetchCategoryDetails error', error);
      if (showLoading && !isLoadMore) {
        EasyLoading.showError(_errorMessage);
      }
    } finally {
      if (isLoadMore) {
        isLoadingMore.value = false;
      } else {
        _isLoading.value = false;
      }
    }
  }

  Future<void> getFilteredProducts(
    String categoryName,
    String filterOption, {
    bool showLoading = true,
    int? page,
    bool isLoadMore = false,
  }) async {
    try {
      if (isLoadMore) {
        isLoadingMore.value = true;
      } else {
        _isLoading.value = true;
      }

      if (showLoading && !isLoadMore) {
        // EasyLoading.show(status: 'Filtering...');
      }

      final currentPage = page ?? _currentPage;

      // Generate the complete URL for debugging
      final baseUrl = ApiConstant.getFilteredProductsUrl(
        categoryName,
        filterOption,
      );
      final queryParams = {
        'sort': filterOption,
        'page': currentPage.toString(),
        'limit': _pageLimit.toString(),
      };

      // Log detailed request information
      AppLoggerHelper.info(
        'Fetching filtered products for: $categoryName, filter: $filterOption, page: $currentPage',
      );
      AppLoggerHelper.debug('Filter API Base URL: $baseUrl');
      AppLoggerHelper.debug('Filter API Query Params: $queryParams');

      // Construct the complete URL manually for logging
      final completeUrl =
          '$baseUrl?${queryParams.entries.map((e) => '${e.key}=${e.value}').join('&')}';
      AppLoggerHelper.debug('Complete Filter API URL: $completeUrl');

      final ResponseData response = await NetworkCaller().getRequest(
        baseUrl,
        queryParams: queryParams,
      );

      // Log the complete response for debugging
      AppLoggerHelper.debug(
        'Filter API Response Status: ${response.isSuccess}',
      );
      AppLoggerHelper.debug(
        'Filter API Response Data: ${response.responseData}',
      );

      if (response.isSuccess) {
        final rawData = response.responseData['data'];
        AppLoggerHelper.debug('Raw data type: ${rawData.runtimeType}');
        AppLoggerHelper.debug('Raw data content: $rawData');

        List<ProductModel> items = [];

        // Handle different API shapes safely
        if (rawData is List) {
          AppLoggerHelper.debug(
            'Processing as List with ${rawData.length} items',
          );
          // rawData is directly the list of products
          items = rawData
              .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
              .toList()
              .reversed
              .toList();

          // If API didn't provide an explicit total, derive from list length
          if (!isLoadMore) {
            totalCategoryProduct.value = items.length;
          }
        } else if (rawData is Map) {
          AppLoggerHelper.debug('Processing as Map - looking for products key');
          // API shape (example from Postman):
          // data: { products: [...], totalCategoryProduct: 27, ... }
          // Read explicit total first
          final dynamic totalVal = rawData['totalCategoryProduct'];
          AppLoggerHelper.debug('Total value from API: $totalVal');
          if (totalVal is int) {
            totalCategoryProduct.value = totalVal;
          } else if (totalVal is String) {
            final parsed = int.tryParse(totalVal) ?? 0;
            totalCategoryProduct.value = parsed;
          }

          // Prefer the explicit 'products' key when present
          final dynamic productsVal = rawData['products'];
          AppLoggerHelper.debug(
            'Products value type: ${productsVal.runtimeType}',
          );
          AppLoggerHelper.debug(
            'Products value length: ${productsVal is List ? productsVal.length : 'Not a list'}',
          );

          if (productsVal is List) {
            items = productsVal
                .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
                .toList()
                .reversed
                .toList();

            AppLoggerHelper.warning(
              'Successfully processed ${items.length} items from products array',
            );

            // If explicit total wasn't provided, fall back to the list length
            if (totalCategoryProduct.value == 0) {
              totalCategoryProduct.value = items.length;
            }
          } else {
            AppLoggerHelper.warning(
              'Unexpected "data.products" shape for filtered category $categoryName: ${productsVal.runtimeType}',
            );
          }
        } else {
          AppLoggerHelper.warning(
            'Unexpected "data" type for filtered products: ${rawData.runtimeType}',
          );
          totalCategoryProduct.value = 0;
        }

        // Update pagination tracking
        _currentPage = currentPage;
        _hasMoreItems =
            items.length >= _pageLimit; // Has more if we got full page

        AppLoggerHelper.warning(
          'Before updating UI - Current list length: ${_productCategoryDetailsList.length}',
        );
        AppLoggerHelper.warning('New items to add/replace: ${items.length}');
        AppLoggerHelper.warning('Is load more: $isLoadMore');

        // Update product list (append for load more, replace for refresh)
        if (isLoadMore) {
          _productCategoryDetailsList.addAll(items);
          AppLoggerHelper.warning(
            'Added items to existing list. New total: ${_productCategoryDetailsList.length}',
          );
        } else {
          _productCategoryDetailsList.clear();
          _productCategoryDetailsList.assignAll(items);
          AppLoggerHelper.warning(
            'Replaced list with new items. New total: ${_productCategoryDetailsList.length}',
          );
        }

        AppLoggerHelper.info(
          'Successfully fetched ${items.length} filtered products for: $categoryName with filter: $filterOption (page: $currentPage, hasMore: $_hasMoreItems)',
        );

        AppLoggerHelper.warning(
          'Final UI state - isLoading: ${_isLoading.value}, isLoadingMore: ${isLoadingMore.value}, list length: ${_productCategoryDetailsList.length}',
        );

        if (showLoading && !isLoadMore) {
          EasyLoading.dismiss();
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch filtered products: $_errorMessage',
        );
        if (showLoading && !isLoadMore) {
          EasyLoading.showError(_errorMessage);
        }
      }
    } catch (error) {
      _errorMessage = 'Failed to load filtered products';
      AppLoggerHelper.error('GetFilteredProducts error', error);
      if (showLoading && !isLoadMore) {
        EasyLoading.showError(_errorMessage);
      }
    } finally {
      AppLoggerHelper.warning(
        'Filter API - Finally block - Setting loading states to false',
      );
      if (isLoadMore) {
        isLoadingMore.value = false;
        AppLoggerHelper.warning('Filter API - Set isLoadingMore to false');
      } else {
        _isLoading.value = false;
        AppLoggerHelper.warning('Filter API - Set _isLoading to false');
      }
      AppLoggerHelper.warning(
        'Filter API - Final loading states - isLoading: ${_isLoading.value}, isLoadingMore: ${isLoadingMore.value}',
      );
    }
  }

  /// Clear all data (useful for logout or data refresh)
  void clearCache() {
    _productCategoryDetailsList.clear();
    _currentPage = 1;
    _hasMoreItems = true;
    _currentFilterOption = '';
    totalCategoryProduct.value = 0;
    AppLoggerHelper.info('Product data cleared (no cache involved)');
  }
}
