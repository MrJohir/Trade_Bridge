# TradeBridge - Dual-Role E-Commerce Marketplace

A comprehensive Flutter-based e-commerce platform that bridges buyers and sellers in a unified marketplace experience. TradeBridge offers a sophisticated dual-role system where users can seamlessly switch between buying and selling, complete with advanced features for inventory management, analytics, payments, and more.

## 📱 Overview

TradeBridge is a full-featured mobile marketplace application built with Flutter that provides:
- **Dual User Roles**: Users can operate as both buyers and sellers within the same app
- **Complete E-Commerce Flow**: From product browsing to checkout and order management
- **Seller Tools**: Advanced inventory management, analytics, promotions, and subscription plans
- **Buyer Experience**: Intuitive shopping, wishlists, cart management, and order tracking
- **Real-time Features**: Push notifications, live order updates, and instant messaging

## ✨ Key Features

### For Buyers
- 🛍️ **Product Browsing**: Browse products with advanced filtering and search
- ❤️ **Wishlist Management**: Save favorite products for later
- 🛒 **Shopping Cart**: Add, remove, and manage cart items
- 💳 **Secure Checkout**: Multiple payment methods with webview integration
- 📦 **Order Tracking**: Real-time order status and history
- 🔄 **Returns & Refunds**: Request refunds and manage return process
- ⭐ **Product Reviews**: Rate and review purchased products
- 🔔 **Push Notifications**: Stay updated on orders and promotions
- 👤 **Profile Management**: Edit profile, change password, manage addresses

### For Sellers
- 📊 **Analytics Dashboard**: Sales analytics with charts and insights
- 📦 **Inventory Management**: Add, edit, and manage products with variations
- 🏷️ **Promotions**: Create and manage promotional campaigns
- 💰 **Subscription Plans**: Choose from multiple pricing tiers (monthly/yearly)
- 📈 **Sales Reports**: Track best-selling products and revenue
- 🚚 **Order Management**: Process orders, manage returns, and handle refunds
- 🏪 **Store Information**: Customize business profile and store details
- 💳 **Payment Methods**: Configure payment options for customers
- 📱 **Business Insights**: Real-time performance metrics and trends

### Common Features
- 🔐 **Authentication**: Secure login/signup with OTP verification
- 🔄 **JWT Token Management**: Automatic token refresh and session handling
- 🌍 **Location Services**: Geocoding and location-based features
- 🔔 **Firebase Integration**: Cloud messaging, analytics, and authentication
- 🎨 **Modern UI/UX**: Responsive design with Flutter ScreenUtil
- 🌐 **Multi-language Support**: Internationalization ready
- 📸 **Image Handling**: Image picker, compression, and caching
- 🔄 **State Management**: GetX for efficient state management

## 🛠️ Tech Stack

### Framework & Language
- **Flutter** (SDK ^3.8.1)
- **Dart** (Latest stable version)

### State Management
- **GetX** (^4.7.2) - Navigation, state management, and dependency injection

### UI/UX Libraries
- **flutter_screenutil** (^5.9.3) - Responsive UI adaptation
- **google_fonts** (^6.3.2) - Typography
- **flutter_svg** (^2.2.0) - SVG rendering
- **flutter_easyloading** (^3.0.5) - Loading indicators
- **shimmer** (^2.0.0) - Skeleton loading effects
- **loading_animation_widget** (^1.3.0) - Custom loading animations

### Data Visualization
- **fl_chart** (^0.66.2) - Charts and graphs
- **syncfusion_flutter_charts** (^31.1.19) - Advanced analytics charts

### Networking & Storage
- **http** - API communication
- **shared_preferences** (^2.5.3) - Local storage
- **path_provider** (^2.1.3) - File system paths
- **cached_network_image** (^3.2.3) - Image caching

### Firebase Services
- **firebase_core** (^4.1.1)
- **firebase_messaging** (^16.0.2) - Push notifications
- **firebase_analytics** (^12.0.3) - User analytics
- **firebase_auth** (^6.1.1) - Authentication
- **awesome_notifications** (^0.10.1) - Local notifications

### Authentication & Security
- **jwt_decoder** (^2.0.1) - JWT token handling
- **dart_jsonwebtoken** (^3.3.1) - Token management
- **pin_code_fields** (^8.0.1) - OTP input

### Location & Maps
- **geolocator** (^14.0.2) - GPS location
- **geocoding** (^4.0.0) - Address resolution

### Media & Files
- **image_picker** (^1.2.0) - Camera/gallery access
- **flutter_image_compress** (^2.0.4) - Image optimization
- **webview_flutter** (^4.13.0) - In-app web views

### UI Components
- **carousel_slider** (^5.1.1) - Image carousels
- **flutter_rating_bar** (^4.0.1) - Star ratings
- **country_picker** (^2.0.27) - Country selection
- **easy_radio** (^0.0.3) - Radio buttons

### Utilities
- **intl** (^0.20.2) - Internationalization
- **logger** (^2.6.2) - Debugging and logging
- **permission_handler** (^12.0.1) - Runtime permissions
- **device_info_plus** (^12.1.0) - Device information

## 📁 Project Structure

```
lib/
├── app.dart                          # Main app configuration
├── main.dart                         # App entry point
├── firebase_options.dart             # Firebase configuration
├── core/                             # Core utilities and shared code
│   ├── bindings/                     # GetX bindings
│   ├── common/                       # Common widgets and styles
│   ├── models/                       # Data models
│   ├── services/                     # API services, storage, etc.
│   ├── theme/                        # App theming
│   └── utils/                        # Utility functions, logging, validators
├── feature/                          # Feature modules
│   ├── buyer/                        # Buyer-specific features
│   │   ├── home_screen/              # Home and product browsing
│   │   ├── product_details/          # Product detail views
│   │   ├── cart/                     # Shopping cart
│   │   ├── checkout/                 # Checkout process
│   │   ├── payment/                  # Payment handling
│   │   ├── order/                    # Order management
│   │   ├── order_confirm/            # Order confirmation
│   │   ├── profile_screen/           # Buyer profile
│   │   ├── notification/             # Notifications
│   │   └── request_and_refund/       # Returns and refunds
│   ├── seller/                       # Seller-specific features
│   │   ├── home/                     # Seller dashboard
│   │   ├── product/                  # Product management
│   │   ├── order/                    # Order processing
│   │   ├── pricing_plan/             # Subscription plans
│   │   └── profile_section/          # Seller profile & settings
│   │       ├── analytics/            # Sales analytics
│   │       ├── promotions_sections/  # Promotion management
│   │       ├── store_information/    # Store settings
│   │       ├── subscription_plan/    # Plan management
│   │       └── payment_method/       # Payment configuration
│   └── common/                       # Shared features
│       ├── auth/                     # Authentication
│       └── onboarding/               # Onboarding screens
└── routes/                           # App routing
    ├── app_routes.dart               # Route definitions
    └── initial_route.dart            # Initial route logic
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (^3.8.1 or higher)
- Dart SDK (Latest stable)
- Android Studio / VS Code with Flutter extensions
- Xcode (for iOS development)
- Firebase account and project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd mamdann71_flutter-main
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Add Android and iOS apps to your Firebase project
   - Download and place configuration files:
     - `google-services.json` in `android/app/`
     - `GoogleService-Info.plist` in `ios/Runner/`
   - Run Firebase CLI to configure:
     ```bash
     flutterfire configure
     ```

4. **Configure API endpoints**
   - Update API base URLs in `lib/core/services/` files
   - Set up authentication tokens and API keys

5. **Run the app**
   ```bash
   # For development
   flutter run

   # For production build
   flutter build apk --release  # Android
   flutter build ios --release  # iOS
   ```

## 🔧 Configuration

### Environment Setup

1. **Android Configuration** (`android/app/build.gradle`)
   - Minimum SDK: 21
   - Target SDK: Latest stable
   - Configure signing keys for release builds

2. **iOS Configuration** (`ios/Runner/Info.plist`)
   - Set app permissions (camera, location, notifications)
   - Configure URL schemes if needed

3. **Firebase Configuration**
   - Enable Authentication (Email/Password, Google Sign-In)
   - Set up Cloud Messaging for push notifications
   - Configure Firebase Analytics

### API Integration

Update API endpoints in:
- `lib/core/services/api_service.dart`
- Configure base URLs for development and production

### Push Notifications

Configure notification settings in:
- `lib/core/services/notification_service.dart`
- Set up Firebase Cloud Messaging
- Configure local notifications with Awesome Notifications

## 📱 Building for Production

### Android
```bash
# Generate release APK
flutter build apk --release

# Generate App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS
```bash
# Build for iOS
flutter build ios --release

# Create IPA for App Store
flutter build ipa --release
```

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Integration tests
flutter drive --target=test_driver/app.dart
```

## 📝 Documentation

Detailed implementation notes are available in the `notes/` directory:
- Analytics implementation
- API integration guides
- Payment setup
- Order management
- Notification configuration
- Performance optimizations
- And more...

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is private and proprietary. All rights reserved.

## 📞 Support

For support, please contact the development team or create an issue in the repository.

## 🔄 Version History

- **v1.0.0** - Initial release
  - Dual-role marketplace functionality
  - Complete buyer and seller features
  - Firebase integration
  - Payment processing
  - Analytics dashboard
  - Push notifications

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- GetX for state management
- Firebase for backend services
- All open-source contributors

---

**Built with ❤️ using Flutter**
