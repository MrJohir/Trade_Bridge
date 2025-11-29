import 'dart:io';

import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:hamdann71/core/models/response_data_model.dart';
import 'package:hamdann71/core/services/network_caller.dart';
import 'package:hamdann71/core/services/storage_services.dart';
import 'package:hamdann71/core/utils/constants/api_constant.dart';
import 'package:http/http.dart' as http;

class EditProductApiController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();

  final RxBool isLoading = false.obs;

  Future<ResponseData> updateProduct({
    required String productId,
    required Map<String, String> fields,
    required List<String> sizes,
    required List<String> colors,
    File? mainImage,
    List<File>? galleryImages,
  }) async {
    isLoading.value = true;
    EasyLoading.show(status: 'Updating product...');

    final token = StorageService.token;
    final url = ApiConstant.updateProductUrl(productId);

    final Map<String, String> requestFields = {
      ...fields,
      'userId': StorageService.userId ?? '',
    };

    final List<http.MultipartFile> multipartFiles = [];

    for (final size in sizes) {
      multipartFiles.add(http.MultipartFile.fromString('availableSizes', size));
    }

    for (final color in colors) {
      multipartFiles.add(
        http.MultipartFile.fromString('availableColors', color),
      );
    }

    if (mainImage != null) {
      multipartFiles.add(
        await http.MultipartFile.fromPath('productImages', mainImage.path),
      );
    }

    if (galleryImages != null) {
      for (final image in galleryImages) {
        multipartFiles.add(
          await http.MultipartFile.fromPath('productImages', image.path),
        );
      }
    }

    try {
      final response = await _networkCaller.multipartRequest(
        url,
        fields: requestFields,
        files: multipartFiles,
        token: token != null ? 'Bearer $token' : null,
        method: 'PUT',
      );

      if (response.isSuccess) {
        EasyLoading.showSuccess('Product updated successfully');
      } else {
        final message = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to update product';
        EasyLoading.showError(message);
      }
      return response;
    } catch (e) {
      EasyLoading.showError('Something went wrong while updating product');
      return ResponseData(
        isSuccess: false,
        statusCode: 500,
        errorMessage: e.toString(),
        responseData: null,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
