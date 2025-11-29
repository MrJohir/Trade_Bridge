# Order Details Feature

This feature implements a pixel-perfect order details screen showing refund request information based on the Figma design.

## Structure

### Models
- `OrderDetailsModel`: Data model for order and refund information

### Controllers  
- `OrderDetailsController`: Handles business logic for accepting/declining refund requests

### Views
#### Screens
- `OrderDetailsScreen`: Main screen showing order details with refund information

#### Widgets
- `OrderCard`: Displays order information in a card format
- `RefundImagesWidget`: Shows refund images in a grid layout  
- `RefundActionButtons`: Accept/Decline action buttons

## Features

- ✅ Pixel-perfect design matching Figma
- ✅ Responsive layout using flutter_screenutil
- ✅ Clean MVC architecture
- ✅ Proper error handling
- ✅ GetX state management
- ✅ Reusable widgets
- ✅ Follows project coding standards

## Usage

Navigate to the screen using:
```dart
Get.to(() => const OrderDetailsScreen());
```

Or use the route:
```dart
Get.toNamed(AppRoute.getOrderDetails());
```

## Mock Data

The controller currently uses mock data. Replace the `_loadOrderDetails()` method with actual API calls to fetch real order data.