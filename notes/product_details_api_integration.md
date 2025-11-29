# Product Details API Integration Implementation

## Overview
This document explains the implementation of API integration for the Product Details Screen, including fetching product data, displaying dynamic content, and handling customer reviews.

## Learning Objectives
- Understand how to fetch and display product data from an API
- Learn to handle optional fields (sizes, colors) dynamically
- Implement add review functionality with star ratings
- Work with reactive state management using GetX

## Architecture (MVC Pattern)

### Model Layer
**File**: `lib/core/models/product_model.dart`

The `ProductModel` class represents product data with the following key changes:
- `variations` field changed from `List<Variation>?` to `List<String>?` to match API response
- All fields are nullable to handle incomplete API data
- Includes nested `Review` model for customer reviews

**Key Fields**:
- `productImages`: List of product image URLs
- `availableSizes`: Optional list of size options
- `availableColors`: Optional list of color hex codes
- `reviews`: List of customer reviews
- `description`: Product description text
- `averageRating`: Average rating from reviews

### Controller Layer
**File**: `lib/feature/buyer/product_details/controllers/product_details_controller.dart`

**Key Features**:
1. **Product Data Management**:
   - `product`: Reactive ProductModel instance
   - `isLoading`: Loading state tracker
   - Fallback dummy images if API doesn't return images

2. **API Methods**:
   - `fetchProductDetails(String productId)`: Fetches product from API
   - `addReview({productId, rating, comment})`: Submits a new review

3. **UI State**:
   - `selectedColorIndex`: Tracks selected color
   - `selectedSizeIndex`: Tracks selected size
   - `selectedImageIndex`: Tracks current image in carousel
   - `quantity`: Product quantity

### View Layer
**Files**: 
- `lib/feature/buyer/product_details/views/screens/product_details_screen.dart`
- Various widget files in `views/widgets/`

## Step-by-Step Implementation Guide

### Step 1: Update ProductModel
Changed `variations` type from complex object to simple string list:

```dart
// Before
final List<Variation>? variations;

// After
final List<String>? variations;
```

This matches the API response where variations is an empty array.

### Step 2: Implement API Calling in Controller

**Fetch Product Details**:
```dart
Future<void> fetchProductDetails(String productId) async {
  try {
    isLoading.value = true;
    EasyLoading.show(status: 'Loading product...');

    final ResponseData response = await NetworkCaller().getRequest(
      ApiConstant.productDetailsUrl(productId),
    );

    if (response.isSuccess) {
      product.value = ProductModel.fromJson(response.responseData['data']);
      isFavorite.value = product.value?.isWishlisted ?? false;
      EasyLoading.dismiss();
    } else {
      errorMessage = response.errorMessage;
      EasyLoading.showError(errorMessage);
      AppLoggerHelper.error('Failed to fetch product details: $errorMessage');
    }
  } catch (error) {
    errorMessage = 'Failed to load product';
    EasyLoading.showError(errorMessage);
    AppLoggerHelper.error('FetchProductDetails error', error);
  } finally {
    isLoading.value = false;
  }
}
```

**Add Review**:
```dart
Future<void> addReview({
  required String productId,
  required double rating,
  required String comment,
}) async {
  try {
    EasyLoading.show(status: 'Submitting review...');
    const String userId = "68e5ea0d01e69ae398bbfd47";

    final ResponseData response = await NetworkCaller().putRequest(
      ApiConstant.productAddReviewUrl(productId),
      body: {
        'userId': userId,
        'rating': rating.toString(),
        'comment': comment,
      },
    );

    if (response.isSuccess) {
      EasyLoading.showSuccess('Review added successfully!');
      await fetchProductDetails(productId);
    } else {
      EasyLoading.showError(response.errorMessage);
    }
  } catch (error) {
    EasyLoading.showError('Failed to submit review');
    AppLoggerHelper.error('AddReview error', error);
  }
}
```

### Step 3: Create Size Selection Widget

**File**: `lib/feature/buyer/product_details/views/widgets/size_selection_widget.dart`

This widget conditionally renders based on `availableSizes`:

```dart
return Obx(() {
  final sizes = controller.product.value?.availableSizes;

  // Don't show if sizes are null or empty
  if (sizes == null || sizes.isEmpty) {
    return const SizedBox.shrink();
  }

  // Render size selection buttons
  return Column(...);
});
```

### Step 4: Update Color Selection Widget

Modified to parse hex color codes from API:

```dart
final colors = controller.product.value?.availableColors;

if (colors == null || colors.isEmpty) {
  return const SizedBox.shrink();
}

// Parse hex colors from API
final List<Color> colorList = colors.map((colorHex) {
  try {
    final hex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  } catch (e) {
    return Colors.grey; // Fallback
  }
}).toList();
```

### Step 5: Update Product Info Widget

Display dynamic data from API:

```dart
return Obx(() {
  final product = controller.product.value;
  final reviewCount = product?.reviews?.length ?? 0;

  return Column(
    children: [
      // Product name
      Text(product?.name ?? 'Product Name'),
      
      // Price
      Text('AED ${product?.price?.toStringAsFixed(2) ?? '0.00'}'),
      
      // Rating stars (filled based on averageRating)
      Row(
        children: List.generate(5, (index) => Icon(
          index < (product?.averageRating ?? 0).floor()
              ? Icons.star
              : Icons.star_border,
        )),
      ),
      
      // Reviews count
      Text('($reviewCount Reviews)'),
      
      // Sold count (using reviews.length)
      Text('$reviewCount Sold'),
      
      // Description
      Text(product?.description ?? 'No description'),
    ],
  );
});
```

### Step 6: Update Image Carousel

Use API images or fallback to dummy images:

```dart
// In controller
List<String> get productImages {
  if (product.value?.productImages != null &&
      product.value!.productImages!.isNotEmpty) {
    return product.value!.productImages!;
  }
  return productImagesss; // Dummy fallback images
}

// In widget
final images = controller.productImages;
```

### Step 7: Implement Customer Reviews

**Display Reviews**:
```dart
return Obx(() {
  final reviews = controller.product.value?.reviews ?? [];

  if (reviews.isEmpty) {
    return Text('No reviews yet. Be the first to review!');
  }

  return ListView.builder(
    itemCount: reviews.length,
    itemBuilder: (context, index) {
      final review = reviews[index];
      return CustomerReviewWidget(
        reviewerName: review.userId ?? 'Anonymous',
        reviewText: review.comment ?? '',
        date: 'Recent',
        rating: review.rating ?? 0.0,
      );
    },
  );
});
```

**Add Review Dialog**:
Used `flutter_rating_bar` package for star rating and `Get.dialog` for modal:

```dart
void _showAddReviewDialog(BuildContext context, ProductDetailsController controller) {
  final RxDouble rating = 5.0.obs;
  final TextEditingController commentController = TextEditingController();

  Get.dialog(
    Dialog(
      backgroundColor: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Text('Add Your Review'),
            
            // Star rating bar
            RatingBar.builder(
              initialRating: 5,
              minRating: 1,
              itemCount: 5,
              onRatingUpdate: (value) => rating.value = value,
            ),
            
            // Comment text field
            CommonTextFeild(
              controller: commentController,
              hintText: 'Write your review here...',
              maxlines: 4,
            ),
            
            // Submit button
            CommonButton(
              text: 'Submit',
              onTap: () async {
                final productId = controller.product.value?.id;
                if (productId != null) {
                  Get.back();
                  await controller.addReview(
                    productId: productId,
                    rating: rating.value,
                    comment: commentController.text.trim(),
                  );
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}
```

### Step 8: Update Product Details Expandable Section

Display description from API:

```dart
Obx(() => ExpandableSection(
  title: 'Product Details',
  isExpanded: isProductDetailsExpanded,
  content: Text(
    controller.product.value?.description ??
        'No product details available.',
  ),
))
```

### Step 9: Screen Initialization

Fetch product when screen loads:

```dart
@override
Widget build(BuildContext context) {
  final String? productId = Get.parameters['productId'] ?? Get.arguments;
  
  if (productId != null && productId.isNotEmpty) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.product.value == null && !controller.isLoading.value) {
        controller.fetchProductDetails(productId);
      }
    });
  }

  return Scaffold(...);
}
```

## Common Issues and Solutions

### Issue 1: Null Safety Errors
**Problem**: API fields might be null or missing.

**Solution**: Use null-aware operators throughout:
```dart
product?.name ?? 'Default Name'
sizes ?? []
colors?.isEmpty ?? true
```

### Issue 2: Color Parsing Failures
**Problem**: Invalid hex color codes from API.

**Solution**: Wrap in try-catch with fallback:
```dart
try {
  return Color(int.parse('FF$hex', radix: 16));
} catch (e) {
  return Colors.grey;
}
```

### Issue 3: Empty Reviews List
**Problem**: Showing empty list when no reviews exist.

**Solution**: Conditional rendering:
```dart
if (reviews.isEmpty) {
  return Text('No reviews yet');
} else {
  return ListView.builder(...);
}
```

## Testing Guidelines

1. **Test with Product ID**: Pass a valid product ID when navigating:
   ```dart
   Get.toNamed('/product-details', arguments: '68e73325dd0b356beaebb63d');
   ```

2. **Test Null Scenarios**:
   - Product with no images
   - Product with no sizes
   - Product with no colors
   - Product with no reviews

3. **Test Add Review**:
   - Submit review with all fields
   - Try empty comment (should show error)
   - Verify list updates after adding review

4. **Test Loading States**:
   - Verify EasyLoading shows during API calls
   - Check error messages display correctly

## Performance Considerations

1. **Image Loading**: Using `Image.network` with error builders prevents crashes on invalid URLs
2. **Reactive Updates**: Obx widgets only rebuild when observed values change
3. **Lazy Loading**: Controller is lazily initialized via GetX bindings
4. **Error Handling**: All API calls wrapped in try-catch to prevent app crashes

## Key Takeaways for Junior Developers

1. **Null Safety First**: Always handle nullable fields from APIs
2. **Separation of Concerns**: Business logic stays in controllers, UI stays in views
3. **User Feedback**: Use EasyLoading for all async operations
4. **Error Logging**: Log all errors with AppLoggerHelper for debugging
5. **Conditional Rendering**: Use `SizedBox.shrink()` to hide optional UI elements
6. **Code Reusability**: Extract repeated patterns into reusable widgets

## Dependencies Added
- `flutter_rating_bar: ^4.0.1` - For star rating input in review dialog

## Files Modified/Created
1. `lib/core/models/product_model.dart` - Updated variations field
2. `lib/feature/buyer/product_details/controllers/product_details_controller.dart` - Added API methods
3. `lib/feature/buyer/product_details/views/screens/product_details_screen.dart` - Added size widget, updated init
4. `lib/feature/buyer/product_details/views/widgets/size_selection_widget.dart` - New widget
5. `lib/feature/buyer/product_details/views/widgets/color_selection_widget.dart` - Updated for API data
6. `lib/feature/buyer/product_details/views/widgets/product_info_widget.dart` - Updated for API data
7. `lib/feature/buyer/product_details/views/widgets/product_image_carousel.dart` - Updated for API images
8. `lib/feature/buyer/product_details/views/widgets/customer_reviews_content.dart` - Added review display and dialog
