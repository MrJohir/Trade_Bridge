# Promotions Feature

A fully functional and pixel-perfect promotions screen for the seller section of the Hamdann71 app.

## Features

- **Responsive Design**: Built using `flutter_screenutil` for consistent sizing across devices
- **Clean Architecture**: Follows MVC pattern with separate controllers, models, and views
- **Reusable Components**: Modular widgets that can be easily reused and maintained
- **State Management**: Uses GetX for efficient state management
- **Pixel Perfect**: Matches the Figma design specifications exactly

## Components

### Controllers
- `PromotionPageController`: Manages business logic for promotions, including search, create, pause, and view details functionality

### Models
- `PromotionModel`: Data model representing a promotion with title, duration, discount, redemptions, sales generated, and active status

### Views

#### Screens
- `PromotionPageScreen`: Main screen displaying the promotions interface

#### Widgets
- `PromotionCardWidget`: Displays individual promotion information with action buttons
- `PromotionSearchWidget`: Search input widget for filtering promotions  
- `CreatePromotionButtonWidget`: Button widget for creating new promotions

## Usage

### Navigation
```dart
// Using GetX navigation
Get.to(() => const PromotionPageScreen());

// Or using named routes
Get.toNamed(AppRoutes.promotions);
```

### Controller Methods
```dart
final controller = Get.put(PromotionPageController());

// Search promotions
controller.searchPromotions('Summer Sale');

// Create new promotion
controller.createNewPromotion();

// Pause/resume promotion
controller.pausePromotion(0);

// View promotion details
controller.viewPromotionDetails(0);
```

## Customization

### Colors
All colors are defined in `AppColors` class and can be easily customized:
- `promotionBackground`: Main background color
- `promotionCardBackground`: Card background color
- `activeStatusBackground`: Active status badge background
- `activeStatusText`: Active status text color

### Text Styles
Text styles use the global `getTextStyle()` function with Poppins font family and responsive sizing.

### Icons
Icons are stored in `assets/icons/` and paths are defined in `IconPath` class:
- `addIcon`: Plus icon for create button
- `pauseIcon`: Pause icon for pause button
- `searchIcon`: Search icon for search field

## Dependencies

- `flutter_screenutil`: For responsive sizing
- `get`: For state management and navigation
- `flutter_svg`: For SVG icon support
- `google_fonts`: For Poppins font family

## File Structure

```
promotion/
├── controllers/
│   └── promotion_controller.dart
├── views/
│   ├── screens/
│   │   └── promotions_screen.dart
│   └── widgets/
│       ├── create_promotion_button_widget.dart
│       ├── promotion_card_widget.dart
│       └── promotion_search_widget.dart
├── routes/
│   └── promotion_routes.dart
└── promotion.dart (export file)
```

## Design Specifications

The implementation follows the Figma design with:
- Background color: `#F8F7F2`
- Primary accent: `#E6FF2A` (bright yellow)
- Text colors: `#333333` (primary), `#898A8E` (secondary)
- Card styling: White background with subtle shadows
- Active status: Green background with darker green text
- Button styling: Rounded corners with appropriate padding and spacing

## Testing

A test file `test_promotions_screen.dart` is provided to run and test the promotions screen in isolation.

```bash
flutter run test_promotions_screen.dart
```