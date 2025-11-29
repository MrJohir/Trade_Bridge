import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:http/http.dart' as http;

class AddProductApiController extends GetxController {
  static AddProductApiController get instance =>
      Get.find<AddProductApiController>();

  var isLoading = false.obs;
  var productResponse = Rxn<dynamic>();

  /// Create Product API with multiple images
  Future<String?> createProduct({
    required String name,
    required String sku,
    required String category,
    required String brand,
    required String gender,
    required List<String> availableSizes,
    required List<String> availableColors,
    required String description,
    required String price,
    required String quantity,
    required List<File> imageFiles,
  }) async {
    isLoading.value = true;
    final url = '${ApiConstant.baseUrl}product/create';

    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Base fields
      request.fields['name'] = name;
      request.fields['userId'] = StorageService.userId ?? '';
      request.fields['sku'] = sku;
      request.fields['category'] = category;
      request.fields['brand'] = brand;
      request.fields['gender'] = gender;
      request.fields['description'] = description;
      request.fields['price'] = price;
      request.fields['quantity'] = quantity;

      // Add repeated form-data fields for sizes & colors (matches Postman format)
      for (final size in availableSizes) {
        request.files.add(
          http.MultipartFile.fromString('availableSizes', size),
        );
      }

      for (final color in availableColors) {
        request.files.add(
          http.MultipartFile.fromString('availableColors', color),
        );
      }

      // Add images
      for (var img in imageFiles) {
        request.files.add(await http.MultipartFile.fromPath('image', img.path));
      }

      // Send request
      var streamedResponse = await request.send();
      var responseString = await streamedResponse.stream.bytesToString();
      var jsonResponse = json.decode(responseString);

      if (jsonResponse['success'] == true) {
        productResponse.value = jsonResponse['data'];
        Get.snackbar('Success', 'Product created successfully!');
        return _extractProductId(jsonResponse['data']);
      } else {
        Get.snackbar(
          'Error',
          jsonResponse['message'] ?? 'Something went wrong',
        );
        return null;
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  String? _extractProductId(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      final id =
          responseData['_id'] ??
          responseData['id'] ??
          responseData['productId'];
      if (id != null) return id.toString();
    }
    return null;
  }
}
