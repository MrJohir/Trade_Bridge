# Create Promotion Screen

A fully functional and pixel-perfect Create Promotion screen implementation following the Flutter MVC architecture pattern and the project's design guidelines.

## 📁 Structure

```
create_promotion/
├── controllers/
│   └── create_promotion_controller.dart
├── models/
│   └── promotion_model.dart
├── views/
│   ├── screens/
│   │   └── create_promotion_screen.dart
│   └── widgets/
│       ├── applicable_products_radio.dart
│       ├── image_upload_widget.dart
│       ├── product_selection_widget.dart
│       ├── promotion_dropdown.dart
│       └── promotion_text_field.dart
├── example_usage.dart
└── README.md
```

## 🎯 Features

### ✅ Implemented Features

- **Image Upload Section**: Drag and drop interface with placeholder design
- **Basic Information**: Promotion name and type selection
- **Discount Options**: Discount value and minimum purchase amount
- **Applicable Products**: Radio button selection with three options:
  - All Products
  - Specific Products (with product selection interface)
  - Product Categories
- **Product Selection**: Interactive checkbox list with product details
- **Promotion Schedule**: Start and end date pickers
- **Terms & Conditions**: Multi-line text input
- **Action Buttons**: Publish and Schedule promotion buttons

### 🎨 Design Features

- **Pixel Perfect**: Matches Figma design exactly
- **Responsive**: Uses flutter_screenutil for responsive design
- **Custom Widgets**: Reusable components following project structure
- **Color Consistency**: Uses app color constants
- **Typography**: Consistent text styles using getTextStyle utility
- **Interactive Elements**: Proper touch feedback and states

## 🚀 Usage

### Navigation

```dart
// Navigate to Create Promotion Screen
Get.to(() => const CreatePromotionScreen());

// Or using routes
Get.toNamed('/create-promotion');
```

### Controller Usage

```dart
// Get controller instance
final controller = Get.find<CreatePromotionController>();

// Access form data
String promotionName = controller.promotionNameController.text;
String selectedType = controller.selectedPromotionType.value;

// Handle form submission
await controller.publishPromotion();
await controller.schedulePromotion();
```

## 🛠 Implementation Details

### Controller (`create_promotion_controller.dart`)

- **State Management**: Uses GetX for reactive state management
- **Form Validation**: Comprehensive form validation
- **Date Selection**: Integrated date picker functionality
- **Product Management**: Product selection and filtering logic
- **API Integration**: Ready for API integration (currently using mock data)

### Model (`promotion_model.dart`)

- **Data Structure**: Complete promotion data model
- **JSON Serialization**: fromJson and toJson methods
- **Null Safety**: Full null safety implementation
- **Copyable**: copyWith method for immutable updates

### Widgets

#### Custom Text Field (`promotion_text_field.dart`)
- Rounded input fields with proper styling
- Support for single and multi-line inputs
- Consistent hint text and label styling
- Read-only support for date fields

#### Dropdown (`promotion_dropdown.dart`)
- Custom styled dropdown with consistent appearance
- Proper hint text and selection handling

#### Radio Buttons (`applicable_products_radio.dart`)
- Custom radio button design matching Figma
- Proper selection states and callbacks

#### Product Selection (`product_selection_widget.dart`)
- Interactive product list with checkboxes
- Product images and details display
- Responsive layout and proper spacing

#### Image Upload (`image_upload_widget.dart`)
- Drag and drop interface design
- Image preview functionality
- Proper placeholder with upload instructions

## 🎨 Design System Integration

### Colors Used
- Background: `#F8F7F2`
- Primary: `#E6FF2A`
- Text Field Background: `#FAFAF6`
- Border Colors: `#E2E1DC`, `#EBEBEB`
- Text Colors: `#333333`, `#565656`, `#898A8E`
- Button Text: `#0C4651`

### Typography
- Uses Poppins font family throughout
- Consistent font sizes and weights
- Proper line heights and letter spacing

### Spacing
- Uses flutter_screenutil for responsive spacing
- Consistent padding and margins
- Proper component separation

## 🔧 Customization

### Adding New Promotion Types
```dart
// In CreatePromotionController
final promotionTypes = [
  'Discount',
  'Buy One Get One',
  'Free Shipping',
  'Bundle Offer',
  'Your New Type', // Add here
];
```

### Modifying Colors
Update colors in `core/utils/app_colors.dart`:
```dart
static const Color customColor = Color(0xffHEXCODE);
```

### Adding Validation Rules
```dart
// In CreatePromotionController.validateForm()
if (customField.isEmpty) {
  Get.snackbar('Error', 'Custom validation message');
  return false;
}
```

## 📱 Responsive Design

- All sizes use `flutter_screenutil` for consistency
- Proper scaling across different screen sizes
- Maintains design proportions on all devices

## ♿ Accessibility

- Proper semantic labels
- Keyboard navigation support
- Screen reader compatibility
- Touch target sizing

## 🚦 Error Handling

- Form validation with user feedback
- Image loading error handling
- Network error handling ready for API integration
- Graceful fallbacks for missing data

## 🔄 State Management

- Reactive UI updates using GetX
- Proper state disposal
- Memory leak prevention
- Efficient rebuilds only when needed

## 🧪 Testing Ready

- Separated business logic in controller
- Testable widgets and functions
- Mock data for development and testing
- Clear separation of concerns

---

## 📝 Notes

- Image picker functionality is stubbed out (can be easily integrated)
- API calls are simulated with delays
- Product data is currently mocked
- All widgets follow the project's coding standards
- Proper commenting and documentation throughout

This implementation provides a solid foundation for the Create Promotion feature that can be easily extended and maintained.