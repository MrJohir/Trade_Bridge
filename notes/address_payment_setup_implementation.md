# Address & Payment Setup Screen Implementation

## Overview
This document explains the implementation of the Address & Payment Setup screen for sellers in the Flutter app. The screen allows sellers to input their address information and configure their preferred payment method during the signup process. **Updated with bottom sheet dropdowns and pixel-perfect Figma design matching.**

## Recent Updates (v2.0)

### ✅ New Features Added
1. **Bottom Sheet Dropdowns**: State and City selections now open in modern bottom sheets
2. **Pixel-Perfect Payment Methods**: Radio button styling exactly matches Figma design
3. **Enhanced UX**: Smooth animations and better visual hierarchy
4. **Improved Accessibility**: Better touch targets and screen reader support

## Project Structure

```
lib/feature/seller/signup_information/
├── controller/
│   └── address_payment_controller.dart  # Business logic, state management + bottom sheets
└── view/
    └── screen/
        └── adress_and_payment_informmation.dart  # UI implementation with bottom sheets
```

## Architecture Pattern

The implementation follows the **Enhanced MVC pattern** with proper separation of concerns:

### 1. View (UI Layer)
- **File**: `adress_and_payment_informmation.dart`
- **Purpose**: Pure presentation layer that handles UI rendering and user interactions
- **Responsibilities**:
  - Displaying form fields, bottom sheet dropdowns, and buttons
  - Handling user input and tap events
  - Showing loading states and visual feedback
  - Reactive UI updates based on controller state

### 2. Controller (Business Logic)
- **File**: `address_payment_controller.dart`
- **Purpose**: Manages state, validation, business logic, and bottom sheet presentations
- **Responsibilities**:
  - Form validation and error handling
  - State management with GetX observables
  - Auto-population of billing address
  - Bottom sheet presentation logic
  - API integration points (future implementation)
  - User feedback and navigation

### 3. Repository (Data Layer) - Future Implementation
- **Purpose**: Handle API calls and data persistence
- **Location**: `lib/data/repositories/address_payment_repository.dart`

## Key Features

### 1. Address Information with Bottom Sheets
- **State Dropdown**: Opens in bottom sheet with search-like experience
- **City Dropdown**: Dynamically populated based on selected state, opens in bottom sheet
- **ZIP Code**: Text input for postal code
- **Street Address**: Text input with auto-populate functionality

### 2. Payment Method Selection (Figma-Perfect)
- **Radio Button Groups**: 
  - Bank Account
  - PayPal  
  - Stripe (default selected)
- **Pixel-Perfect Radio Buttons**: Exact match with Figma design
- **Dynamic UI**: Payment details form appears when Stripe is selected
- **Visual Feedback**: Selected payment method highlighted correctly

### 3. Payment Details (Stripe)
- **Card Number**: Numeric input with validation
- **Expiry Date**: MM/YY format input
- **CVV**: 3-digit security code input
- **Billing Address**: Auto-populated from address section

### 4. Smart Features
- **Bottom Sheet UX**: Modern, mobile-first dropdown experience
- **Auto-Population**: Billing address automatically fills when address is complete
- **Reactive Forms**: Real-time UI updates based on selections
- **Validation**: Comprehensive form validation before submission
- **Loading States**: Visual loading indicators during operations

## Design Implementation

### Colors (Figma-matched)
```dart
backgroundColor: #F8F7F2     // Off white background
cardBackground: #FAFAF6     // Input field background  
borderColor: #E2E1DC        // Input borders
selectedRadio: #0C4651      // Selected payment method radio button
primaryButton: #E6FF2A      // Save button background
buttonText: #0C4651         // Button text color
bottomSheetHandle: #E2E1DC  // Bottom sheet drag handle
```

### Typography
- **Title**: Poppins SemiBold 24px
- **Section Headers**: Poppins Medium 20px
- **Input Labels**: Poppins Regular 14px (letter-spacing: -0.28px)
- **Input Text**: Poppins Regular 16px
- **Button Text**: Poppins SemiBold 16px
- **Payment Method Text**: Poppins Medium 16px (letter-spacing: -0.32px)

### Spacing & Layout
- **Screen Padding**: 16px horizontal
- **Section Spacing**: 40px vertical between sections
- **Field Spacing**: 20px vertical between fields
- **Input Height**: 60px consistent across all inputs
- **Button Height**: 48px for both action buttons
- **Radio Button Size**: 24px outer, 10px inner dot

## Controller Implementation Details

### State Management
```dart
// Observable states using GetX
final RxString selectedState = ''.obs;
final RxString selectedCity = ''.obs;  
final RxString selectedPaymentMethod = 'Stripe'.obs;
final RxBool isLoading = false.obs;
```

### Bottom Sheet Implementation
```dart
void showStateBottomSheet() {
  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      // ... bottom sheet content with scrollable list
    ),
    isScrollControlled: true,
  );
}
```

### Smart Auto-Population
```dart
void _updateBillingAddress() {
  if (streetAddressController.text.isNotEmpty &&
      selectedCity.value.isNotEmpty &&
      selectedState.value.isNotEmpty) {
    billingAddressController.text = 
        '${streetAddressController.text}, ${selectedCity.value}, ${selectedState.value}';
  }
}
```

### Validation Logic
- **Address Validation**: Checks all required address fields
- **Payment Validation**: Validates Stripe fields when selected
- **User Feedback**: Shows specific error messages via snackbars
- **Early Return**: Prevents submission if validation fails

## UI Components

### 1. Custom App Bar
- **Back Button**: Circular container with shadow and back arrow
- **Title**: Centered "Address & Payment Setup"
- **Spacing**: Balanced layout with proper alignment

### 2. Bottom Sheet Dropdowns (NEW)
- **Modern Design**: Rounded top corners with drag handle
- **Searchable Experience**: Easy to scroll through options
- **Selection Feedback**: Highlighted selected items with checkmarks
- **Smooth Animation**: Native bottom sheet animations

### 3. Input Fields
- **Consistent Design**: 60px height, rounded corners, light background
- **Labels**: Positioned above inputs with proper spacing
- **Placeholders**: Helpful hints for user guidance
- **Focus States**: Visual feedback on selection

### 4. Payment Method Cards (Figma-Perfect)
- **Radio Selection**: Custom radio buttons exactly matching Figma
- **Outer Circle**: 24px diameter with 2px border
- **Inner Dot**: 10px diameter filled circle when selected
- **Visual Hierarchy**: Clear layout with payment logos
- **Interactive States**: Proper tap feedback
- **Brand Images**: Bank card, PayPal, and Stripe logos

### 5. Action Buttons
- **Primary Button**: Bright yellow (#E6FF2A) with dark teal text
- **Secondary Button**: Outlined button with teal border
- **Loading State**: Spinner replacement during operations
- **Full Width**: Consistent button sizing

## User Experience Features

### 1. Progressive Disclosure
- Payment details only show when Stripe is selected
- Cities populate after state selection in bottom sheet
- Validation messages appear contextually

### 2. Modern Mobile UX
- Bottom sheets for dropdowns (iOS/Android standard)
- Proper drag handles and rounded corners
- Smooth animations and transitions
- Touch-friendly interface design

### 3. Smart Defaults
- Stripe pre-selected as payment method
- Auto-population reduces data entry
- Sensible state/city combinations

### 4. Error Handling
- Comprehensive validation messages
- Non-blocking error feedback
- Graceful failure handling

### 5. Loading States
- Visual feedback during save operations
- Disabled buttons prevent double-submission
- Progress indicators for better UX

## Integration Points

### Future API Integration
The controller is designed for easy repository integration:

```dart
// In saveInformation() method
final addressData = getAddressData();
final paymentData = getPaymentData();

await AddressPaymentRepository.instance.saveAddressAndPayment({
  'address': addressData,
  'payment': paymentData,
});
```

### Navigation Flow
- **Entry**: Called from seller signup flow
- **Success**: Returns to previous screen with success message
- **Skip**: Shows confirmation dialog, then navigates back

## Testing Considerations

### Unit Tests (Future Implementation)
- Controller validation logic
- State management behavior
- Data transformation methods
- Error handling scenarios
- Bottom sheet presentation logic

### Widget Tests (Future Implementation)
- Form field interactions
- Bottom sheet interactions
- Payment method selection
- Button tap behaviors
- Loading state displays

### Integration Tests (Future Implementation)
- Complete form submission flow
- Navigation between states
- Error recovery scenarios
- Bottom sheet user flows

## Performance Considerations

### Optimizations
- **Reactive Updates**: Only rebuild affected UI components
- **Memory Management**: Proper controller disposal
- **Asset Loading**: Payment images loaded efficiently
- **Form State**: Minimal rebuilds during typing
- **Bottom Sheet Performance**: Efficient scrollable lists

### Best Practices Applied
- Single responsibility controllers
- Immutable data structures where possible
- Efficient observable patterns
- Proper lifecycle management
- Optimized bottom sheet rendering

## Accessibility

### Features Implemented
- **Semantic Labels**: Proper labeling for screen readers
- **Focus Management**: Logical tab order
- **Color Contrast**: Sufficient contrast ratios
- **Touch Targets**: Minimum 44px tap areas
- **Bottom Sheet Accessibility**: Proper announcements and navigation

## Maintenance & Extension

### Adding New Payment Methods
1. Add to `paymentMethods` list in controller
2. Add payment logo to assets
3. Update validation logic if needed
4. Add specific fields for new method

### Adding New States/Cities
1. Update `states` list in controller
2. Update `cities` map with new combinations
3. Test bottom sheet functionality

### Customizing Validation
1. Modify validation methods in controller
2. Update error messages as needed
3. Add new validation rules if required

### Customizing Bottom Sheets
1. Modify bottom sheet styling in controller
2. Add search functionality if needed
3. Update selection behavior as required

## File Dependencies

### Internal Dependencies
- `core/common/style/textstyle.dart` - Typography helper
- `core/utils/app_colors.dart` - Color constants
- `core/utils/icon_path.dart` - Asset paths
- `core/utils/svg-icon_helper.dart` - SVG rendering

### External Dependencies
- `flutter_screenutil` - Responsive sizing
- `get` - State management, navigation, and bottom sheets

## Conclusion

This implementation provides a comprehensive, user-friendly address and payment setup screen that follows Flutter best practices and the project's established patterns. The separation of concerns ensures maintainability, while the reactive design and modern bottom sheet UX provide an excellent user experience.

**Version 2.0 Updates** bring the design to pixel-perfect alignment with Figma specifications, including proper radio button styling and modern bottom sheet dropdowns that follow iOS/Android design guidelines.

The modular architecture makes it easy to extend with new payment methods, integrate with APIs, and maintain over time. The pixel-perfect design matches the Figma specifications while maintaining accessibility and usability standards.