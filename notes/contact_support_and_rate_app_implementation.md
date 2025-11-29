# Contact Support and Rate App Implementation

## Overview
This document explains the implementation of Contact Support API functionality and Rate App feature in the Flutter app. The implementation includes professional user feedback systems and app rating mechanisms accessible from both seller and buyer profile screens.

## Learning Objectives
- Understand support ticket system integration with backend APIs
- Learn app rating implementation patterns
- Implement professional user feedback collection
- Handle API integration for support ticket creation
- Create user-friendly rating dialogs and instructions

## Architecture (MVC Pattern)

### Model Layer
- **Support Request Model**: Contains support ticket data structure
- **API Response Models**: Handle support API response data parsing

### View Layer
- **ContactSupportScreen**: UI for submitting support requests
- **Profile Screens**: Both seller and buyer profiles with support/rating access
- **Rating Dialogs**: Professional rating prompt and instruction dialogs

### Controller Layer
- **ContactSupportController**: Manages support ticket creation and API calls
- **ProfileController (Seller)**: Handles seller profile navigation and rating
- **ProfileController (Buyer)**: Handles buyer profile navigation and rating

## Implementation Details

### 1. Contact Support API Integration

#### Key Features
- **Form Validation**: Subject and message validation with minimum length requirements
- **API Integration**: Creates support tickets via POST request to backend
- **Loading States**: Professional loading indicators with EasyLoading
- **Success Feedback**: Displays ticket ID and confirmation message
- **Error Handling**: Comprehensive error handling with user-friendly messages

#### API Specification
- **Endpoint**: `POST /support/create`
- **Authentication**: Bearer token from StorageService
- **Request Body**:
```json
{
  "userId": "68e365e87429b60318a32ed8",
  "supportSubject": "Order not delivered", 
  "supportMessage": "My order #ORD-12345 was supposed to be delivered yesterday but I haven't received it yet."
}
```

- **Success Response**:
```json
{
  "success": true,
  "message": "Support ticket created successfully",
  "data": {
    "userId": "68e365e87429b60318a32ed8",
    "supportSubject": "Order not delivered",
    "supportMessage": "My order #ORD-12345 was supposed to be delivered yesterday but I haven't received it yet.",
    "status": "Pending",
    "_id": "68e77390756f99f907373083",
    "ticketId": "TICKET-864301-9215",
    "createdAt": "2025-10-09T08:34:24.301Z",
    "updatedAt": "2025-10-09T08:34:24.301Z",
    "__v": 0
  }
}
```

#### Controller Implementation
```dart
class ContactSupportController extends GetxController {
  final subjectController = TextEditingController();
  final messageController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final RxBool isLoading = false.obs;

  Future<void> submitSupportRequest() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      EasyLoading.show(status: 'Submitting request...');

      final userId = StorageService.userId;
      final token = StorageService.token;

      final requestBody = {
        'userId': userId,
        'supportSubject': subjectController.text.trim(),
        'supportMessage': messageController.text.trim(),
      };

      final response = await networkCaller.postRequest(
        ApiConstant.baseUrl + ApiConstant.createSupportTicket,
        body: requestBody,
        token: 'Bearer $token',
      );

      if (response.isSuccess) {
        // Extract ticket ID and show success
        final ticketId = response.responseData['data']['ticketId'];
        EasyLoading.showSuccess('Support ticket created successfully!\\nTicket ID: $ticketId');
        
        _clearForm();
        await Future.delayed(const Duration(milliseconds: 2000));
        Get.back();
      } else {
        EasyLoading.showError(response.errorMessage);
      }
    } catch (error) {
      EasyLoading.showError('Network error. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
```

### 2. Rate App Functionality

#### Key Features
- **Professional Dialogs**: Beautiful confirmation and instruction dialogs
- **User-Friendly Experience**: Clear step-by-step rating instructions
- **Cross-Platform Support**: Instructions for both Android and iOS
- **Non-Intrusive**: "Later" option for users who don't want to rate immediately

#### Implementation Approach
Since direct app store navigation requires additional packages not in the project, the implementation uses professional dialog-based instructions:

1. **Initial Dialog**: Asks user if they want to rate the app
2. **Instruction Dialog**: Provides step-by-step instructions for rating on both platforms
3. **Graceful Handling**: Users can decline or postpone rating

#### Dialog Implementation
```dart
void _openAppForRating() {
  Get.dialog(
    AlertDialog(
      title: const Text('Rate Our App'),
      content: const Text(
        'We hope you\\'re enjoying our app! Would you like to rate us on the app store? Your feedback helps us improve.',
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Later'),
        ),
        TextButton(
          onPressed: () {
            Get.back();
            _showRatingInstructions();
          },
          child: const Text('Rate Now'),
        ),
      ],
    ),
  );
}

void _showRatingInstructions() {
  Get.dialog(
    AlertDialog(
      title: const Text('Rate Hamdann71'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('To rate our app:'),
          SizedBox(height: 8),
          Text('📱 On Android:'),
          Text('• Open Google Play Store'),
          Text('• Search for "Hamdann71"'),
          Text('• Tap "Rate & Review"'),
          SizedBox(height: 12),
          Text('🍎 On iOS:'),
          Text('• Open App Store'),
          Text('• Search for "Hamdann71"'),
          Text('• Scroll down and tap "Write a Review"'),
          SizedBox(height: 12),
          Text('Thank you for your support! 🙏'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Got it!'),
        ),
      ],
    ),
  );
}
```

### 3. Navigation Integration

#### Profile Screen Integration
Both seller and buyer profile screens include Support & Help sections with:

- **Contact & Support**: Navigates to ContactSupportScreen
- **Rate App**: Opens rating dialog system

#### Seller Profile Controller
```dart
void navigateToContactSupport() {
  Get.toNamed(AppRoute.getContactSupport());
  debugPrint('Navigate to Contact & Support');
}

void navigateToRateApp() {
  _openAppForRating();
  debugPrint('Navigate to Rate App');
}
```

#### Buyer Profile Controller
```dart
void onContactSupportTap() {
  Get.toNamed(AppRoute.getContactSupport());
  print('Contact support tapped');
}

void onRateAppTap() {
  _openAppForRating();
  print('Rate app tapped');
}
```

### 4. Form Validation

#### Subject Validation
- **Required**: Subject cannot be empty
- **Minimum Length**: At least 5 characters
- **Trimmed Input**: Automatically removes leading/trailing whitespace

#### Message Validation
- **Required**: Message cannot be empty
- **Minimum Length**: At least 10 characters
- **Meaningful Content**: Ensures users provide sufficient detail

#### Validation Implementation
```dart
String? validateSubject(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a subject';
  }
  if (value.trim().length < 5) {
    return 'Subject must be at least 5 characters';
  }
  return null;
}

String? validateMessage(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter your message';
  }
  if (value.trim().length < 10) {
    return 'Message must be at least 10 characters';
  }
  return null;
}
```

## Code Examples

### API Integration with Error Handling
```dart
Future<void> submitSupportRequest() async {
  if (!formKey.currentState!.validate()) return;

  try {
    isLoading.value = true;
    EasyLoading.show(status: 'Submitting request...');

    final userId = StorageService.userId;
    final token = StorageService.token;

    if (userId == null || token == null) {
      EasyLoading.showError('User session expired. Please login again.');
      return;
    }

    final requestBody = {
      'userId': userId,
      'supportSubject': subjectController.text.trim(),
      'supportMessage': messageController.text.trim(),
    };

    final networkCaller = NetworkCaller();
    final url = ApiConstant.baseUrl + ApiConstant.createSupportTicket;
    final response = await networkCaller.postRequest(
      url,
      body: requestBody,
      token: 'Bearer $token',
    );

    if (response.isSuccess) {
      final responseData = response.responseData;
      String ticketId = 'N/A';
      
      if (responseData is Map && 
          responseData['data'] is Map && 
          responseData['data']['ticketId'] != null) {
        ticketId = responseData['data']['ticketId'].toString();
      }

      EasyLoading.showSuccess('Support ticket created successfully!\\nTicket ID: $ticketId');
      
      _clearForm();
      await Future.delayed(const Duration(milliseconds: 2000));
      Get.back();
    } else {
      EasyLoading.showError(response.errorMessage.isNotEmpty 
          ? response.errorMessage 
          : 'Failed to submit support request. Please try again.');
    }
  } catch (error) {
    EasyLoading.showError('Network error. Please check your connection and try again.');
  } finally {
    isLoading.value = false;
  }
}
```

### Professional Rating Dialog
```dart
void _openAppForRating() {
  Get.dialog(
    AlertDialog(
      title: const Text('Rate Our App'),
      content: const Text(
        'We hope you\\'re enjoying our app! Would you like to rate us on the app store? Your feedback helps us improve.',
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Later'),
        ),
        TextButton(
          onPressed: () {
            Get.back();
            _showRatingInstructions();
          },
          child: const Text('Rate Now'),
        ),
      ],
    ),
  );
}
```

## Testing Guidelines

### Contact Support Testing
1. **Form Validation**: Test all validation rules for subject and message
2. **API Integration**: Test successful ticket creation and error scenarios
3. **Loading States**: Verify EasyLoading appears and disappears correctly
4. **Success Flow**: Test ticket ID display and navigation back
5. **Error Handling**: Test network errors and invalid responses

### Rate App Testing
1. **Dialog Flow**: Test initial rating dialog and user interaction
2. **Instructions**: Verify rating instructions display correctly
3. **Navigation**: Test "Later" and "Rate Now" button functionality
4. **User Experience**: Ensure non-intrusive and professional experience

## Performance Considerations

### Memory Management
- **Controller Disposal**: Properly dispose text controllers in onClose()
- **Dialog Management**: Ensure dialogs are properly closed
- **State Cleanup**: Clear form data after successful submission

### Network Optimization
- **Request Validation**: Validate form before making API calls
- **Error Retry**: Provide clear error messages for retry scenarios
- **Timeout Handling**: Handle network timeout gracefully

### User Experience
- **Loading Feedback**: Professional loading indicators throughout
- **Success Confirmation**: Clear confirmation with ticket ID
- **Error Communication**: User-friendly error messages

## Security Considerations

### Data Validation
- **Input Sanitization**: Trim and validate all user inputs
- **Length Limits**: Enforce reasonable character limits
- **SQL Injection Prevention**: Backend handles parameterized queries

### Authentication
- **Token Validation**: Check token existence before API calls
- **Session Management**: Handle expired sessions gracefully
- **User ID Verification**: Ensure valid user ID from storage

## Future Enhancements

1. **Direct App Store Integration**: Add url_launcher package for direct store navigation
2. **Rating Tracking**: Track if user has already rated to avoid repeated prompts
3. **Support Categories**: Add predefined support categories for better organization
4. **Attachment Support**: Allow users to attach screenshots or files
5. **Real-time Support**: Integrate chat functionality for immediate support
6. **Rating Analytics**: Track rating requests and completion rates
7. **Localization**: Support multiple languages for global users

## Related Files

### Controllers
- `lib/feature/seller/profile_section/contact_support/controllers/contact_support_controller.dart`
- `lib/feature/seller/profile_section/profile/controllers/profile_controller.dart`
- `lib/feature/buyer/profile_screen/controllers/profile_controller.dart`

### Views
- `lib/feature/seller/profile_section/contact_support/views/screens/contact_support_screen.dart`
- `lib/feature/seller/profile_section/profile/views/screens/profile_screen.dart`
- `lib/feature/buyer/profile_screen/views/screens/profile_screen_B.dart`

### Configuration
- `lib/core/utils/constants/api_constant.dart`
- `lib/routes/app_routes.dart`
- `lib/core/services/storage_services.dart`
- `lib/core/services/network_caller.dart`

This implementation provides a comprehensive support system with professional user experience, robust error handling, and scalable architecture for future enhancements.