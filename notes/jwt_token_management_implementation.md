# JWT Token Management & Automatic Refresh Implementation

## Overview

This document explains the comprehensive JWT token management system implemented in the app, including automatic token expiration detection, refresh mechanisms, and best practices for authenticated API calls.

## Learning Objectives

By the end of this implementation, you will understand:
- How to use JWT tokens for authentication in Flutter
- How to decode JWT tokens and check expiration
- How to implement automatic token refresh
- How to create secure API call wrappers
- How to handle token-based authentication at scale

## Architecture Overview

### Core Components

1. **TokenController** - Main controller handling all token operations
2. **StorageService** - Secure token storage and retrieval
3. **NetworkCaller** - HTTP client for API calls
4. **JWT Decoder** - Token parsing and validation

### MVC Pattern Implementation

```
Model (Data Layer):
├── JWT Token (access & refresh)
├── User authentication data
└── Token metadata (expiration, etc.)

View (UI Layer):
├── No direct token handling
├── Uses controllers for auth state
└── Displays token status if needed

Controller (Business Logic):
├── TokenController - Token management
├── Login/Signup controllers - Initial auth
└── Other controllers - Use token service
```

## Step-by-Step Implementation

### 1. Dependencies Setup

First, we added the JWT decoder package:

```yaml
dependencies:
  jwt_decoder: ^2.0.1
```

### 2. TokenController Implementation

The `TokenController` is the central component managing all token operations:

```dart
class TokenController extends GetxController {
  static TokenController get instance => Get.find();
  
  // Observable to track token refresh status
  final RxBool isRefreshingToken = false.obs;
  
  // Automatic token checking
  @override
  void onInit() {
    super.onInit();
    _startTokenExpirationCheck();
  }
}
```

#### Key Methods:

**1. Token Expiration Check:**
```dart
bool isTokenExpiredOrAboutToExpire() {
  final String? accessToken = StorageService.token;
  if (accessToken == null) return true;
  
  final bool isExpired = JwtDecoder.isExpired(accessToken);
  final DateTime expirationDate = JwtDecoder.getExpirationDate(accessToken);
  final Duration timeUntilExpiry = expirationDate.difference(DateTime.now());
  
  // Consider expired if expires within 5 minutes
  return isExpired || timeUntilExpiry.inMinutes <= 5;
}
```

**2. Automatic Token Refresh:**
```dart
Future<bool> refreshAccessToken() async {
  if (isRefreshingToken.value) {
    // Wait for current refresh to complete
    while (isRefreshingToken.value) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    return StorageService.hasToken();
  }
  
  isRefreshingToken.value = true;
  
  // Call refresh API and update stored token
  final ResponseData response = await NetworkCaller().postRequest(
    ApiConstant.sendRefreshTokenUrl,
    token: StorageService.token ?? '',
    body: {'refresh_token': StorageService.refreshToken},
  );
  
  // Handle response and update storage
  // ... implementation details
}
```

**3. Secure API Call Wrapper:**
```dart
Future<ResponseData> makeAuthenticatedRequest({
  required Future<ResponseData> Function(String token) networkCall,
  int maxRetries = 1,
}) async {
  final String? validToken = await getValidToken();
  if (validToken == null) {
    return ResponseData(/* unauthorized response */);
  }
  
  final ResponseData response = await networkCall(validToken);
  
  // Handle 401 responses with automatic retry
  if (response.statusCode == 401 && attempts == 0) {
    final bool refreshSuccess = await refreshAccessToken();
    if (refreshSuccess) {
      // Retry with new token
    }
  }
  
  return response;
}
```

### 3. Controller Registration

The TokenController is registered as a permanent singleton in `controller_binder.dart`:

```dart
class ControllerBinder extends Bindings {
  @override
  void dependencies() {
    // Token Controller (permanent singleton for token management)
    Get.put<TokenController>(TokenController(), permanent: true);
    
    // Other controllers...
  }
}
```

### 4. Automatic Token Monitoring

The controller starts automatic monitoring when initialized:

```dart
void _startTokenExpirationCheck() {
  // Check every 2 minutes
  Future.delayed(const Duration(minutes: 2), () {
    _checkAndRefreshTokenIfNeeded();
    _startTokenExpirationCheck(); // Continue checking
  });
}
```

## Usage Examples

### 1. Basic Token Validation

```dart
// In any controller
final tokenController = TokenController.instance;

// Check if token is valid
if (tokenController.isTokenExpiredOrAboutToExpire()) {
  // Handle expired token
  final bool refreshed = await tokenController.refreshAccessToken();
  if (!refreshed) {
    // Redirect to login
  }
}
```

### 2. Secure API Calls

```dart
// Method 1: Using the wrapper (Recommended)
final ResponseData response = await TokenController.instance.makeAuthenticatedRequest(
  networkCall: (token) => NetworkCaller().getRequest(
    ApiConstant.userProfileUrl,
    token: token,
  ),
);

// Method 2: Manual token validation
final String? validToken = await TokenController.instance.getValidToken();
if (validToken != null) {
  final response = await NetworkCaller().getRequest(
    ApiConstant.userProfileUrl,
    token: validToken,
  );
}
```

### 3. Controller Integration Example

```dart
class UserProfileController extends GetxController {
  final RxBool isLoading = false.obs;
  final Rx<User?> user = Rx<User?>(null);
  
  Future<void> fetchUserProfile() async {
    try {
      isLoading.value = true;
      
      // Use the secure wrapper for authenticated requests
      final ResponseData response = await TokenController.instance.makeAuthenticatedRequest(
        networkCall: (token) => NetworkCaller().getRequest(
          ApiConstant.userProfileUrl,
          token: token,
        ),
      );
      
      if (response.isSuccess) {
        user.value = User.fromJson(response.responseData['data']);
        EasyLoading.showSuccess('Profile loaded');
      } else {
        EasyLoading.showError(response.errorMessage);
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching user profile: $e', e);
      EasyLoading.showError('Failed to load profile');
    } finally {
      isLoading.value = false;
    }
  }
}
```

## API Integration Details

### Refresh Token API

**Endpoint:** `POST /auth/refresh-token`

**Request Body:**
```json
{
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Response:**
```json
{
  "success": true,
  "message": "Refresh token generated successfully!",
  "data": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpYXQiOjE3NjA4NjM4MTUsImV4cCI6MTc2MDk1MDIxNX0.SRL7-C5dzj3UgAHnhaQhnml7ee9YUikutZn1ZeLSzvQ"
}
```

### Token Storage

Tokens are securely stored using `SharedPreferences`:

```dart
// Access token (short-lived)
static String? get token => _preferences?.getString(_tokenKey);

// Refresh token (long-lived)
static String? get refreshToken => _preferences?.getString(_refreshTokenKey);

// Check if user has valid authentication
static bool hasToken() => _preferences?.getString(_tokenKey) != null;
```

## Security Considerations

### 1. Token Expiration Buffer

The system considers tokens "expired" if they expire within 5 minutes, preventing edge cases where tokens expire during API calls.

### 2. Concurrent Refresh Protection

Multiple simultaneous refresh attempts are prevented using the `isRefreshingToken` flag and async waiting.

### 3. Automatic Cleanup

When tokens are refreshed:
- Old access token is removed first
- New token is saved with existing user data
- All related authentication data is preserved

### 4. Error Handling

Comprehensive error handling for:
- Network failures during refresh
- Invalid refresh tokens
- Server errors
- JWT decoding failures

## Testing Guidelines

### 1. Unit Tests

Test key functionality:

```dart
void main() {
  group('TokenController Tests', () {
    test('should detect expired tokens', () {
      // Test token expiration detection
    });
    
    test('should refresh token successfully', () {
      // Test successful token refresh
    });
    
    test('should handle refresh failures', () {
      // Test error scenarios
    });
  });
}
```

### 2. Integration Tests

Test the complete flow:
- Login → Token Storage → API Calls → Token Refresh → Continued Usage

### 3. Manual Testing Scenarios

1. **Token Expiration:**
   - Modify JWT expiration to expire soon
   - Verify automatic refresh triggers
   - Confirm API calls continue working

2. **Network Failures:**
   - Simulate network errors during refresh
   - Verify graceful error handling
   - Test retry mechanisms

3. **Invalid Refresh Token:**
   - Test with invalid/expired refresh token
   - Verify user is redirected to login

## Performance Considerations

### 1. Background Monitoring

- Token checking runs every 2 minutes
- Lightweight JWT parsing operations
- Minimal battery/performance impact

### 2. Efficient Storage

- Only necessary token data is stored
- SharedPreferences for fast access
- Minimal memory footprint

### 3. Network Optimization

- Single refresh API call per session
- Concurrent request protection
- Automatic retry mechanisms

## Common Issues and Solutions

### 1. Token Decode Errors

**Problem:** JWT decoder throws exceptions
**Solution:** Comprehensive try-catch blocks with fallback logic

### 2. Storage Null Values

**Problem:** SharedPreferences returns null
**Solution:** Null-safe operators and default values

### 3. Concurrent Refresh Calls

**Problem:** Multiple controllers trying to refresh simultaneously
**Solution:** Mutex-like protection with `isRefreshingToken` flag

### 4. API Call During Refresh

**Problem:** API calls made while token is being refreshed
**Solution:** Queue and retry mechanism in `makeAuthenticatedRequest`

## Future Enhancements

### 1. Advanced Features

- Biometric authentication for sensitive operations
- Multi-device token management
- Token rotation policies
- Advanced security monitoring

### 2. Performance Improvements

- Token prediction algorithms
- Preemptive refresh strategies
- Caching optimizations
- Background sync capabilities

### 3. Developer Tools

- Token debugging utilities
- Authentication flow visualization
- Performance monitoring dashboard
- Automated testing tools

## Conclusion

This JWT token management system provides:

- **Automatic** token expiration detection and refresh
- **Secure** token storage and handling
- **Reliable** API authentication
- **Scalable** architecture for growing apps
- **Developer-friendly** APIs for easy integration

The implementation follows Flutter/Dart best practices, uses the established MVC pattern, and provides comprehensive error handling and logging for maintainable, production-ready code.

## Code Quality Checklist

- ✅ Uses package imports (not relative)
- ✅ Implements proper error handling with `AppLoggerHelper`
- ✅ Uses `EasyLoading` for user feedback
- ✅ Follows GetX patterns with `.obs` and controllers
- ✅ Registered in `controller_binder.dart`
- ✅ Includes comprehensive documentation
- ✅ Handles edge cases and concurrent operations
- ✅ Uses null-safe Dart patterns throughout
- ✅ Follows single responsibility principle
- ✅ Implements proper separation of concerns

The implementation is ready for production use and can be extended for additional authentication features as needed.