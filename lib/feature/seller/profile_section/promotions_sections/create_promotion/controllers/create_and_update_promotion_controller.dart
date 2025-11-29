import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_image_compress/flutter_image_compress.dart';

import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:hamdann71/core/utils/logging/logger.dart';
import 'package:hamdann71/feature/seller/home/controllers/seller_home_controller.dart';
import 'package:hamdann71/feature/seller/home/models/marketing_promotion_model.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion/controllers/promotion_page_controller.dart';
import 'package:hamdann71/feature/seller/product/product_home/model/seller_product_model.dart';
import 'package:hamdann71/feature/seller/profile_section/promotions_sections/promotion_details/model/summer_sale_details_model.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// controller for create promotion screen
/// handles form data and business logic
class CreatePromotionController extends GetxController {
  CreatePromotionController({this.initialPromotion, this.isEdit = false})
    : _networkCaller = NetworkCaller(),
      _picker = ImagePicker(),
      promotionId = initialPromotion?.id;

  // services
  final NetworkCaller _networkCaller;
  final ImagePicker _picker;

  final bool isEdit;
  final SummerSaleDetailsModel? initialPromotion;
  final String? promotionId;
  final RxString existingImageUrl = ''.obs;

  // form controllers
  final promotionNameController = TextEditingController();
  final discountValueController = TextEditingController();
  final minimumPurchaseController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final termsController = TextEditingController();

  // observable variables
  final isLoading = false.obs;
  final isFetchingProducts = false.obs;
  final selectedApplicableProducts = 'allProducts'.obs;
  final productSearchQuery = ''.obs;

  final Rx<File?> selectedImageFile = Rx<File?>(null);
  final Rx<DateTime?> _selectedStartDate = Rx<DateTime?>(null);
  final Rx<DateTime?> _selectedEndDate = Rx<DateTime?>(null);

  static const int _maxUploadFileSizeBytes = 2 * 1024 * 1024; // 2MB
  bool get hasExistingImage => existingImageUrl.value.isNotEmpty;
  bool get hasLocalImage => selectedImageFile.value != null;

  // promotion type mapping: label -> backend value
  final Map<String, String> _promotionTypeMap = const {
    'Percentage Discount': 'percentage',
    'Fixed Amount Off': 'fixed',
  };
  final RxString selectedPromotionType = ''.obs;

  String _labelForPromotionType(String backendValue) {
    for (final entry in _promotionTypeMap.entries) {
      if (entry.value.toLowerCase() == backendValue.toLowerCase()) {
        return entry.key;
      }
    }
    return promotionTypes.first;
  }

  String _formatEditableNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  String _resolveImageUrl(String imagePath) {
    if (imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) {
      return imagePath;
    }
    final uri = Uri.tryParse(ApiConstant.baseUrl);
    if (uri == null) return imagePath;
    final origin = uri.origin;
    final normalizedPath = imagePath.startsWith('/')
        ? imagePath
        : '/$imagePath';
    return '$origin$normalizedPath';
  }

  List<String> get promotionTypes => _promotionTypeMap.keys.toList();
  String get _promotionTypeBackendValue =>
      _promotionTypeMap[selectedPromotionType.value]?.toString() ?? '';

  // products
  final RxList<SellerProductModel> products = <SellerProductModel>[].obs;
  final RxList<SellerProductModel> filteredProducts =
      <SellerProductModel>[].obs;
  final RxSet<String> selectedProductIds = <String>{}.obs;

  // categories
  final RxList<String> categories = <String>[
    'Fashion',
    'Food',
    'Beauty',
    'Perfume',
  ].obs;
  final RxSet<String> selectedCategories = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    if (isEdit && initialPromotion != null) {
      _hydrateInitialData(initialPromotion!);
    } else {
      selectedPromotionType.value = promotionTypes.first;
      selectedApplicableProducts.value = 'allProducts';
    }
    fetchSellerProducts();
  }

  void _hydrateInitialData(SummerSaleDetailsModel promotion) {
    promotionNameController.text = promotion.promotionName;
    discountValueController.text = _formatEditableNumber(
      promotion.discountValue,
    );
    minimumPurchaseController.text = _formatEditableNumber(
      promotion.minimumPurchase,
    );

    selectedPromotionType.value = _labelForPromotionType(
      promotion.promotionType,
    );

    final start = promotion.startDate;
    final end = promotion.endDate;
    _selectedStartDate.value = start;
    _selectedEndDate.value = end;
    startDateController.text = _formatDateForDisplay(start);
    endDateController.text = _formatDateForDisplay(end);

    final applicable = promotion.applicableType.isNotEmpty
        ? promotion.applicableType
        : 'allProducts';
    selectApplicableProducts(applicable);

    if (applicable == 'specificProducts' &&
        promotion.specificProducts.isNotEmpty) {
      selectedProductIds.addAll(promotion.specificProducts);
      selectedProductIds.refresh();
    }

    if (applicable == 'productCategories' &&
        promotion.productCategories.isNotEmpty) {
      selectedCategories.addAll(promotion.productCategories);
      selectedCategories.refresh();
    }

    existingImageUrl.value = _resolveImageUrl(promotion.promotionImage);
  }

  @override
  void onClose() {
    promotionNameController.dispose();
    discountValueController.dispose();
    minimumPurchaseController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    termsController.dispose();
    super.onClose();
  }

  /// fetch seller products for selection
  Future<void> fetchSellerProducts() async {
    final sellerId = StorageService.userId;
    final token = StorageService.token;

    if (sellerId == null || sellerId.isEmpty || token == null) {
      Get.snackbar('Error', 'Missing seller information');
      return;
    }

    try {
      isFetchingProducts.value = true;
      final response = await _networkCaller.getRequest(
        ApiConstant.sellerProductsUrl(sellerId),
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        final dynamic data = response.responseData;
        final List<dynamic>? items = data is Map<String, dynamic>
            ? data['data'] as List<dynamic>? ??
                  data['products'] as List<dynamic>? ??
                  data['items'] as List<dynamic>?
            : data is List
            ? data
            : null;

        if (items != null) {
          final result = items
              .whereType<Map<String, dynamic>>()
              .map(SellerProductModel.fromJson)
              .toList();
          products.assignAll(result);
          filteredProducts.assignAll(result);
        } else {
          products.clear();
          filteredProducts.clear();
        }
      } else {
        Get.snackbar('Error', response.errorMessage);
        products.clear();
        filteredProducts.clear();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load products');
      products.clear();
      filteredProducts.clear();
    } finally {
      isFetchingProducts.value = false;
    }
  }

  /// handle image selection from gallery
  Future<void> selectImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        final file = File(image.path);
        final exists = file.existsSync();
        AppLoggerHelper.debug(
          '[Promotion] Image selected -> path: ${image.path}, exists: $exists',
        );
        if (!exists) {
          Get.snackbar('Error', 'Unable to read selected image file');
          return;
        }
        final File processedFile = await _ensureFileWithinLimit(file);
        final int originalSize = await file.length();
        final int finalSize = await processedFile.length();
        AppLoggerHelper.debug(
          '[Promotion] Image prepared -> originalSize: $originalSize, finalSize: $finalSize',
        );
        existingImageUrl.value = '';
        selectedImageFile.value = processedFile;
      }
    } catch (e) {
      AppLoggerHelper.error('[Promotion] Image selection failed', e);
      Get.snackbar('Error', 'Unable to select image');
    }
  }

  /// handle promotion type selection
  void selectPromotionType(String type) {
    selectedPromotionType.value = type;
  }

  /// handle applicable products selection
  void selectApplicableProducts(String type) {
    selectedApplicableProducts.value = type;
    if (type == 'allProducts') {
      selectedProductIds.clear();
      selectedCategories.clear();
    } else if (type == 'specificProducts') {
      selectedCategories.clear();
    } else if (type == 'productCategories') {
      selectedProductIds.clear();
    }
  }

  /// toggle product selection
  void toggleProductSelection(String productId) {
    if (selectedProductIds.contains(productId)) {
      selectedProductIds.remove(productId);
    } else {
      selectedProductIds.add(productId);
    }
    selectedProductIds.refresh();
  }

  /// toggle category selection
  void toggleCategorySelection(String category) {
    if (selectedCategories.contains(category)) {
      selectedCategories.remove(category);
    } else {
      selectedCategories.add(category);
    }
    selectedCategories.refresh();
  }

  /// filter products by search term
  void filterProducts(String query) {
    productSearchQuery.value = query;
    if (query.trim().isEmpty) {
      filteredProducts.assignAll(products);
      return;
    }

    final lower = query.toLowerCase();
    filteredProducts.assignAll(
      products.where(
        (product) =>
            product.name.toLowerCase().contains(lower) ||
            product.sku.toLowerCase().contains(lower),
      ),
    );
  }

  /// select start date
  Future<void> selectStartDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initial = _selectedStartDate.value ?? now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (picked != null) {
      final DateTime normalized = DateTime(
        picked.year,
        picked.month,
        picked.day,
      );
      _selectedStartDate.value = normalized;
      startDateController.text = _formatDateForDisplay(normalized);

      // reset end date if it's before the new start date
      if (_selectedEndDate.value != null &&
          _selectedEndDate.value!.isBefore(normalized)) {
        _selectedEndDate.value = null;
        endDateController.clear();
      }
    }
  }

  /// select end date
  Future<void> selectEndDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = _selectedStartDate.value != null
        ? _selectedStartDate.value!.add(const Duration(days: 1))
        : now.add(const Duration(days: 1));
    final DateTime initial = _selectedEndDate.value ?? firstDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(firstDate) ? firstDate : initial,
      firstDate: firstDate,
      lastDate: firstDate.add(const Duration(days: 365)),
    );

    if (picked != null) {
      final DateTime normalized = DateTime(
        picked.year,
        picked.month,
        picked.day,
      );
      _selectedEndDate.value = normalized;
      endDateController.text = _formatDateForDisplay(normalized);
    }
  }

  /// validate form data
  bool validateForm({required bool isPublishing}) {
    final name = promotionNameController.text.trim();
    final discount = discountValueController.text.trim();
    final minimum = minimumPurchaseController.text.trim();

    if (name.isEmpty) {
      Get.snackbar('Error', 'Please enter promotion name');
      return false;
    }

    if (_promotionTypeBackendValue.isEmpty) {
      Get.snackbar('Error', 'Please select promotion type');
      return false;
    }

    if (discount.isEmpty || double.tryParse(discount) == null) {
      Get.snackbar('Error', 'Please enter a valid discount value');
      return false;
    }

    if (minimum.isEmpty || double.tryParse(minimum) == null) {
      Get.snackbar('Error', 'Please enter a valid minimum purchase amount');
      return false;
    }

    if (_selectedStartDate.value == null) {
      Get.snackbar('Error', 'Please select start date');
      return false;
    }

    if (_selectedEndDate.value == null) {
      Get.snackbar('Error', 'Please select end date');
      return false;
    }

    if (selectedApplicableProducts.value == 'specificProducts' &&
        selectedProductIds.isEmpty) {
      Get.snackbar('Error', 'Please select at least one product');
      return false;
    }

    if (selectedApplicableProducts.value == 'productCategories' &&
        selectedCategories.isEmpty) {
      Get.snackbar('Error', 'Please select at least one category');
      return false;
    }

    if (!hasLocalImage && !hasExistingImage) {
      Get.snackbar('Error', 'Please upload a promotion image');
      return false;
    }

    if (isPublishing &&
        _selectedStartDate.value!.isAfter(_selectedEndDate.value!)) {
      Get.snackbar('Error', 'End date must be after start date');
      return false;
    }
    return true;
  }

  /// publish promotion (active immediately)
  Future<void> publishPromotion() async {
    await _submitPromotion(isPublishing: true);
  }

  /// schedule promotion (saved but inactive)
  Future<void> schedulePromotion() async {
    await _submitPromotion(isPublishing: false);
  }

  Future<void> _submitPromotion({required bool isPublishing}) async {
    if (!validateForm(isPublishing: isPublishing)) return;

    final token = StorageService.token;
    final sellerId = StorageService.userId;
    if (token == null) {
      Get.snackbar('Error', 'Missing authentication token');
      return;
    }

    if (!isEdit && (sellerId == null || sellerId.isEmpty)) {
      Get.snackbar('Error', 'Missing seller credentials');
      return;
    }

    final File? imageFile = selectedImageFile.value;
    if (imageFile != null && !imageFile.existsSync()) {
      AppLoggerHelper.warning(
        '[Promotion] Selected image file missing on disk: ${imageFile.path}',
      );
      Get.snackbar('Error', 'Selected image file is missing');
      return;
    }

    try {
      isLoading.value = true;

      final uri = Uri.parse(
        isEdit && promotionId != null
            ? ApiConstant.updatePromotionUrl(promotionId!)
            : ApiConstant.createPromotionUrl,
      );

      final request = http.MultipartRequest(isEdit ? 'PUT' : 'POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['promotionName'] = promotionNameController.text.trim()
        ..fields['promotionType'] = _promotionTypeBackendValue
        ..fields['discountValue'] = discountValueController.text.trim()
        ..fields['minimumPurchase'] = minimumPurchaseController.text.trim()
        ..fields['startDate'] = _formatDateForRequest(_selectedStartDate.value!)
        ..fields['endDate'] = _formatDateForRequest(_selectedEndDate.value!)
        ..fields['isActive'] = isPublishing.toString()
        ..fields['applicableType'] = selectedApplicableProducts.value;

      if (sellerId != null && sellerId.isNotEmpty) {
        request.fields['sellerId'] = sellerId;
      }

      final refreshToken = StorageService.refreshToken;
      if (refreshToken != null && refreshToken.isNotEmpty) {
        request.headers['Cookie'] = 'refreshToken=$refreshToken';
      }

      AppLoggerHelper.debug(
        '[Promotion] Submitting promotion -> fields: ${request.fields}',
      );

      final terms = termsController.text.trim();
      if (terms.isNotEmpty) {
        request.fields['termsConditions'] = terms;
      }

      if (selectedApplicableProducts.value == 'allProducts') {
        final ids = selectedProductIds.isNotEmpty
            ? selectedProductIds.toList()
            : promotionId != null && initialPromotion != null
            ? initialPromotion!.allProducts
            : <String>[];
        request.fields['allProducts'] = jsonEncode(ids);
        request.fields['specificProducts'] = jsonEncode([]);
        request.fields['productCategories'] = jsonEncode([]);
      } else if (selectedApplicableProducts.value == 'specificProducts') {
        request.fields['allProducts'] = jsonEncode([]);
        request.fields['specificProducts'] = jsonEncode(
          selectedProductIds.toList(),
        );
        request.fields['productCategories'] = jsonEncode([]);
      } else if (selectedApplicableProducts.value == 'productCategories') {
        request.fields['allProducts'] = jsonEncode([]);
        request.fields['specificProducts'] = jsonEncode([]);
        request.fields['productCategories'] = jsonEncode(
          selectedCategories.toList(),
        );
      }

      if (imageFile != null) {
        AppLoggerHelper.debug(
          '[Promotion] Image file -> path: ${imageFile.path}, length: ${await imageFile.length()} bytes',
        );

        final mediaType = _resolveMediaType(imageFile);
        if (mediaType == null) {
          AppLoggerHelper.warning(
            '[Promotion] Unsupported image type for file: ${imageFile.path}',
          );
          Get.snackbar('Error', 'Unsupported image type');
          isLoading.value = false;
          return;
        }

        AppLoggerHelper.debug(
          '[Promotion] Detected media type: ${mediaType.type}/${mediaType.subtype}',
        );

        request.files.add(
          await http.MultipartFile.fromPath(
            'promotionImage',
            imageFile.path,
            contentType: mediaType,
            filename: p.basename(imageFile.path),
          ),
        );
      }

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();
      final decoded = jsonDecode(responseBody);
      AppLoggerHelper.debug(
        '[Promotion] Response status: ${streamedResponse.statusCode}, body: $responseBody',
      );

      final statusCode = streamedResponse.statusCode;
      if ((statusCode == 200 || statusCode == 201) &&
          decoded is Map<String, dynamic> &&
          decoded['success'] == true) {
        final successMessage = isEdit
            ? (isPublishing
                  ? 'Promotion updated and activated'
                  : 'Promotion updated and saved as draft')
            : (isPublishing
                  ? 'Promotion published successfully'
                  : 'Promotion scheduled successfully');
        Get.snackbar('Success', successMessage);
        _notifyPromotionList(decoded['data']);
        Get.back(result: true);
      } else {
        String? error;
        if (decoded is Map<String, dynamic>) {
          error =
              decoded['message']?.toString() ??
              decoded['error']?.toString() ??
              decoded['errors']?.toString();
        } else if (responseBody.isNotEmpty) {
          error = responseBody;
        }
        final errorMessage =
            error ??
            streamedResponse.reasonPhrase ??
            'Failed to submit promotion';
        Get.snackbar(
          'Error',
          errorMessage.contains('Only image')
              ? 'Only image files allowed'
              : errorMessage,
        );
      }
    } catch (e) {
      AppLoggerHelper.error('[Promotion] Submission failed', e);
      Get.snackbar('Error', 'Failed to submit promotion');
    } finally {
      isLoading.value = false;
    }
  }

  Future<File> _ensureFileWithinLimit(File file) async {
    final int fileSize = await file.length();
    if (fileSize <= _maxUploadFileSizeBytes) {
      return file;
    }

    try {
      final Directory tempDir = await getTemporaryDirectory();
      File? bestCandidate;
      int quality = 80;

      while (quality >= 30) {
        final String targetPath = p.join(
          tempDir.path,
          'promotion_${DateTime.now().millisecondsSinceEpoch}_q$quality${p.extension(file.path)}',
        );

        final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
          file.path,
          targetPath,
          quality: quality,
        );

        if (compressed == null) {
          break;
        }

        final File compressedFile = File(compressed.path);
        final int compressedSize = await compressedFile.length();

        AppLoggerHelper.debug(
          '[Promotion] Compression attempt -> quality: $quality, size: $compressedSize bytes',
        );

        bestCandidate = compressedFile;

        if (compressedSize <= _maxUploadFileSizeBytes) {
          return compressedFile;
        }

        quality -= 15;
      }

      if (bestCandidate != null && await bestCandidate.length() < fileSize) {
        return bestCandidate;
      }
    } catch (e) {
      AppLoggerHelper.error('[Promotion] Image compression failed', e);
    }

    return file;
  }

  MediaType? _resolveMediaType(File file) {
    final extension = p.extension(file.path).toLowerCase();
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return MediaType('image', 'jpeg');
      case '.png':
        return MediaType('image', 'png');
      case '.gif':
        return MediaType('image', 'gif');
      case '.webp':
        return MediaType('image', 'webp');
      case '.bmp':
        return MediaType('image', 'bmp');
      case '.heic':
        return MediaType('image', 'heic');
      default:
        return null;
    }
  }

  void _notifyPromotionList(dynamic data) {
    if (Get.isRegistered<PromotionPageController>()) {
      final controller = Get.find<PromotionPageController>();
      controller.fetchPromotions();
    } else if (Get.isRegistered<SellerHomeController>()) {
      // optional: update marketing promotions model if available
      final sellerHomeController = Get.find<SellerHomeController>();
      if (data is Map<String, dynamic>) {
        final promotion = MarketingPromotionModel.fromJson(data);
        sellerHomeController.addOrUpdatePromotion(promotion);
      }
    }
  }

  String _formatDateForDisplay(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }

  String _formatDateForRequest(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day).toIso8601String();
  }
}
