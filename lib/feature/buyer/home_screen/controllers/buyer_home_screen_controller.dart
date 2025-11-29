import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/models/product_model.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/buyer/home_screen/models/buyer_home_carousel_model.dart';
import 'package:hamdann71/feature/buyer/home_screen/models/buyer_single_promortion_product_model.dart';
import 'package:hamdann71/feature/buyer/home_screen/models/category_model.dart';

class BuyerHomeScreenController extends GetxController {
  static BuyerHomeScreenController get instance => Get.find();
  final RxBool _isLoading = false.obs;
  int _ongoingRequests = 0;

  // Reactive getter so views can observe loading state inside Obx
  RxBool get isLoadingRx => _isLoading;

  final RxList<ProductModel> _bestSellingProducts = <ProductModel>[].obs;

  // Reactive getter for the list so views can observe changes inside Obx
  RxList<ProductModel> get bestSellingProductsRx => _bestSellingProducts;

  final RxList<ProductModel> _newArrivalProducts = <ProductModel>[].obs;
  RxList<ProductModel> get newArrivalProductsRx => _newArrivalProducts;

  final RxList<BuyerHomeCarouselModel> _buyerHomeCarouselModelList =
      <BuyerHomeCarouselModel>[].obs;

  final RxList<CategoryModel> _categoryModelList = <CategoryModel>[].obs;
  RxList<CategoryModel> get categoryModelListRx => _categoryModelList;

  RxList<BuyerHomeCarouselModel> get buyerHomeCarouselModelListRx =>
      _buyerHomeCarouselModelList;

  final RxList<BuyerSinglePromortionProductModel> _singlePromotionProductsList =
      <BuyerSinglePromortionProductModel>[].obs;
  RxList<BuyerSinglePromortionProductModel> get singlePromotionProductsListRx =>
      _singlePromotionProductsList;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  @override
  void onInit() {
    fetchInitialData();
    super.onInit();
  }

  /// Fetch initial data when controller is initialized
  Future<void> fetchInitialData() async {
    await Future.wait([
      fetchBestSellingProducts(),
      fetchNewArrivalProducts(),
      fetchPromotionalBanners(),
      fetchAllCategories(),
    ]);
  }

  /// Refresh all data - used by pull to refresh
  Future<void> refreshAllData() async {
    _bestSellingProducts.clear();
    _newArrivalProducts.clear();
    await fetchInitialData();
  }

  Future<void> fetchBestSellingProducts() async {
    _startLoading();

    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.bestSellingProductsUrl,
      );

      AppLoggerHelper.info(
        'Best Selling Products API Response: ${response.responseData}',
      );

      if (response.isSuccess) {
        _bestSellingProducts.clear();
        for (var item in response.responseData['data']) {
          _bestSellingProducts.add(ProductModel.fromJson(item));
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch best selling products: $_errorMessage',
        );
      }
    } catch (error) {
      _errorMessage = 'Failed to load best selling products';
      AppLoggerHelper.error('FetchBestSellingProducts error', error);
    } finally {
      _stopLoading();
    }
  }

  Future<void> fetchNewArrivalProducts() async {
    _startLoading();

    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.newArrivalProductsUrl,
      );
      AppLoggerHelper.info(
        'New Arrival Products API Response: ${response.responseData}',
      );

      if (response.isSuccess) {
        _newArrivalProducts.clear();
        for (var item in response.responseData['data']) {
          _newArrivalProducts.add(ProductModel.fromJson(item));
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch new arrival products: $_errorMessage',
        );
      }
    } catch (error) {
      _errorMessage = 'Failed to load new arrival products';
      AppLoggerHelper.error('FetchNewArrivalProducts error', error);
    } finally {
      _stopLoading();
    }
  }

  Future<void> fetchPromotionalBanners() async {
    _startLoading();

    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.promotionalBannersUrl,
      );

      AppLoggerHelper.warning(
        'Promotional Banners API Response: ${response.responseData}',
      );

      if (response.isSuccess) {
        _buyerHomeCarouselModelList.clear();
        final dataList = response.responseData['data'];
        if (dataList is List) {
          for (var item in dataList) {
            try {
              _buyerHomeCarouselModelList.add(
                BuyerHomeCarouselModel.fromDynamic(item),
              );
            } catch (e) {
              AppLoggerHelper.error('Failed to parse a carousel item', e);
            }
          }
        } else {
          AppLoggerHelper.warning(
            'promotional banners data is not a list: ${dataList.runtimeType}',
          );
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch promotional banners: $_errorMessage',
        );
      }
    } catch (error) {
      _errorMessage = 'Failed to load promotional banners';
      AppLoggerHelper.error('FetchPromotionalBanners error', error);
    } finally {
      _stopLoading();
    }
  }

  Future<void> fetchSinglePromotionProducts(String promotionId) async {
    _startLoading();

    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.getSinglePromotionProductsUrl(promotionId),
      );

      AppLoggerHelper.info(
        'Single Promotion Products API Response: ${response.responseData['data']['allProducts']}',
      );
      AppLoggerHelper.info(
        'Single Promotion Products API Response: ${response.responseData['success']}',
      );

      if (response.isSuccess) {
        // The API returns a promotion object under `data` which contains
        // `allProducts` and `specificProducts`. Parse the promotion object
        // into our BuyerSinglePromortionProductModel and add it to the list.
        _singlePromotionProductsList.clear();
        final data = response.responseData['data'];
        if (data is Map<String, dynamic> || data is Map) {
          final promotionMap = data is Map<String, dynamic>
              ? data
              : Map<String, dynamic>.from(data as Map);
          _singlePromotionProductsList.add(
            BuyerSinglePromortionProductModel.fromJson(promotionMap),
          );
        } else {
          // If the API unexpectedly returns a list, try to extract product entries
          if (data is List) {
            // create a fake promotion container
            final promo = {
              '_id': promotionId,
              'sellerId': '',
              'allProducts': data,
              'specificProducts': [],
            };
            _singlePromotionProductsList.add(
              BuyerSinglePromortionProductModel.fromJson(promo),
            );
          }
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error(
          'Failed to fetch single promotion products: $_errorMessage',
        );
      }
    } catch (error) {
      _errorMessage = 'Failed to load single promotion products';
      AppLoggerHelper.error('FetchSinglePromotionProducts error', error);
    } finally {
      _stopLoading();
    }
  }

  void _startLoading() {
    _ongoingRequests++;
    if (_ongoingRequests == 1) {
      _isLoading.value = true;
    }
  }

  void _stopLoading() {
    if (_ongoingRequests > 0) {
      _ongoingRequests--;
    }
    if (_ongoingRequests == 0) {
      _isLoading.value = false;
    }
  }

  Future<void> fetchAllCategories() async {
    _startLoading();

    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiConstant.getAllCategoriesUrl,
      );

      AppLoggerHelper.warning(
        'All Categories API Response: ${response.responseData}',
      );

      if (response.isSuccess) {
        _categoryModelList.clear();
        for (var item in response.responseData['data']) {
          _categoryModelList.add(CategoryModel.fromJson(item));
        }
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error('Failed to fetch all categories: $_errorMessage');
      }
    } catch (error) {
      _errorMessage = 'Failed to load all categories';
      AppLoggerHelper.error('FetchAllCategories error', error);
    } finally {
      _stopLoading();
    }
  }

  Future<void> addViews(String promotionId) async {
    _startLoading();

    try {
      final ResponseData response = await NetworkCaller().patchRequest(
        ApiConstant.addViewsUrl(promotionId),
      );

      AppLoggerHelper.warning(
        'All Categories API Response: ${response.responseData}',
      );

      if (response.isSuccess) {
      } else {
        _errorMessage = response.errorMessage;
        AppLoggerHelper.error('Failed to fetch all categories: $_errorMessage');
      }
    } catch (error) {
      _errorMessage = 'Failed to load all categories';
      AppLoggerHelper.error('FetchAllCategories error', error);
    } finally {
      _stopLoading();
    }
  }
}
