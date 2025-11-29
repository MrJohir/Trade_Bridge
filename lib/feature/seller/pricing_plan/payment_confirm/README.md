# Payment Confirm Feature

This feature implements the "Pay & Confirm" screen as designed in Figma. It provides a clean interface for users to select payment methods and confirm their payment.

## Structure

```
payment_confirm/
├── controllers/
│   └── payment_confirm_controller.dart  # Handles payment logic and state
├── views/
│   ├── screens/
│   │   └── payment_confirm_screen.dart   # Main screen implementation
│   └── widgets/
│       └── payment_method_card.dart      # Reusable payment method card
└── payment_confirm.dart                  # Export file
```

## Features

- **Responsive Design**: Uses ScreenUtil for consistent sizing across devices
- **Common Widgets**: Integrates with existing CommonAppbar and CommonButton
- **State Management**: Uses ChangeNotifier pattern for clean state management
- **Payment Methods**: Currently supports Stripe with extensible architecture
- **User Feedback**: Shows loading states and success/error messages

## Usage

```dart
import 'package:hamdann71/feature/seller/pricing_plan/payment_confirm/payment_confirm.dart';

// Navigate to payment confirmation
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const PaymentConfirmScreen(),
  ),
);
```

## Customization

### Adding New Payment Methods

To add new payment methods, update the `PaymentMethodCard` widget's `_getPaymentMethodLogo()` method:

```dart
case 'paypal':
  return // PayPal logo implementation
case 'apple_pay':
  return // Apple Pay logo implementation
```

### Extending Controller

The `PaymentConfirmController` can be extended to integrate with actual payment processors:

```dart
Future<void> processPayment() async {
  // Integrate with Stripe SDK
  // or other payment processing services
}
```

## Design System

- **Colors**: Uses AppColors from the app's design system
- **Typography**: Uses Poppins font via getTextStyle()
- **Spacing**: Follows consistent spacing patterns with ScreenUtil
- **Shadows**: Matches Figma design with custom box shadows

## Integration Points

- Uses existing `CommonAppbar` for consistent navigation
- Uses existing `CommonButton` for consistent button styling
- Follows the app's color scheme and typography system