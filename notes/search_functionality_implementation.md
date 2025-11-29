# Search Functionality Implementation for Product Category Details

## Overview
This document explains the implementation of search functionality in the Product Category Details screen, allowing users to search for products within a specific category with real-time results and pagination support.

## Learning Objectives
- Understand how to implement real-time search with API integration
- Learn to manage search state with GetX reactive programming
- Implement search UI with smooth transitions
- Handle search pagination with existing filter functionality
- Provide proper UX feedback for search states

## Architecture Implementation

### MVC Pattern Applied
```
Model:
- ProductModel: Represents search result products
- API: Search endpoint with pagination

View:
- ProductCategoryDetailsScreen: Search UI with animated search bar
- CommonSearchBar: Reusable search input widget

Controller:
- ProductCategoryDetailsController: Search logic, state management, API calls
```

## Key Features Implemented

### 1. Dynamic Search Bar in AppBar
```dart
// AppBar switches between title and search bar based on search state
title: Obx(() {
  if (controller.isSearchActive.value) {
    return CommonSearchBar(
      controller: controller.searchController,
      hintText: 'Search in $categoryName...',
      onChanged: controller.onSearchChanged,
      // ...
    );
  } else {
    return Text(categoryName);
  }
}),
```

### 2. Search State Management
```dart
// Reactive search state properties
final RxBool isSearchActive = false.obs;
final TextEditingController searchController = TextEditingController();
final RxString searchQuery = ''.obs;

// Toggle between search and normal mode
void toggleSearch() {
  isSearchActive.value = !isSearchActive.value;
  if (!isSearchActive.value) {
    // Reset to normal view when closing search
    searchController.clear();
    searchQuery.value = '';
    // Restore previous filter state
  }
}
```

### 3. Real-time Search Implementation
```dart
void onSearchChanged(String query) {
  searchQuery.value = query;
  if (query.trim().isEmpty) {
    // Show filtered products when search is cleared
    if (selectedFilterValue == 'All') {
      fetchCategoryDetails(_currentCategoryName);
    } else {
      setSelectedFilter(selectedFilterValue);
    }
  } else {
    // Perform search immediately
    searchProducts(_currentCategoryName, query.trim());
  }
}
```

### 4. Search API Integration
```dart
// API endpoint for search
static String getSearchProductsUrl(String categoryName) =>
    "${baseUrl}product/getSingleCategory/$categoryName";

// Search API call with pagination
Future<void> searchProducts(String categoryName, String query, {
  bool showLoading = true,
  int? page,
  bool isLoadMore = false,
}) async {
  // API call with query parameters
  final ResponseData response = await NetworkCaller().getRequest(
    ApiConstant.getSearchProductsUrl(categoryName),
    queryParams: {
      'page': currentPage.toString(),
      'limit': _pageLimit.toString(),
      'search': query, // Search parameter
    },
  );
  // Handle response and update UI
}
```

## Implementation Steps

### Step 1: Update API Constants
```dart
// Add search URL method in ApiConstant class
static String getSearchProductsUrl(String categoryName) =>
    "${baseUrl}product/getSingleCategory/$categoryName";
```

### Step 2: Add Search State to Controller
```dart
// Search-related reactive properties
final RxBool isSearchActive = false.obs;
final TextEditingController searchController = TextEditingController();
final RxString searchQuery = ''.obs;
```

### Step 3: Implement Search Methods
```dart
// Toggle search mode
void toggleSearch() { /* Implementation */ }

// Handle search input changes
void onSearchChanged(String query) { /* Implementation */ }

// API call for search
Future<void> searchProducts(...) { /* Implementation */ }
```

### Step 4: Update UI Components
```dart
// Dynamic AppBar
appBar: AppBar(
  title: Obx(() => isSearchActive.value 
    ? CommonSearchBar(...)  // Search input
    : Text(categoryName)    // Category title
  ),
  actions: [
    // Toggle icon: search ↔ close
    Obx(() => GestureDetector(
      onTap: controller.toggleSearch,
      child: controller.isSearchActive.value 
        ? Icon(Icons.close) 
        : SvgIconHelper.buildIcon(assetPath: IconPath.searchIcon),
    )),
  ],
)
```

### Step 5: Update Content Sections
```dart
// Conditional content based on search state
Obx(() {
  if (controller.isSearchActive.value && controller.searchQuery.value.isNotEmpty) {
    // Show search results info
    return _buildSearchResultsHeader();
  } else {
    // Show filter section
    return _buildFilterSection();
  }
}),
```

### Step 6: Enhanced Empty States
```dart
// Different empty states for search vs normal view
if (controller.isSearchActive.value && controller.searchQuery.value.isNotEmpty) {
  return Column(
    children: [
      Icon(Icons.search_off, size: 64),
      Text('No products found for "${controller.searchQuery.value}"'),
      Text('Try searching with different keywords'),
    ],
  );
} else {
  return Text('No products found');
}
```

### Step 7: Update Pagination Logic
```dart
// Handle search pagination in loadMoreItems
Future<void> loadMoreItems(String categoryName) async {
  if (searchQuery.value.isNotEmpty) {
    // Load more search results
    await searchProducts(categoryName, searchQuery.value, isLoadMore: true);
  } else if (_currentFilterOption.isNotEmpty) {
    // Load more filtered products
    await getFilteredProducts(categoryName, _currentFilterOption, isLoadMore: true);
  } else {
    // Load more regular products
    await fetchCategoryDetails(categoryName, isLoadMore: true);
  }
}
```

## API Integration Details

### Search URL Format
```
GET /api/v1/product/getSingleCategory/{categoryName}?page=1&limit=10&search={query}
```

### Example Request
```
GET /api/v1/product/getSingleCategory/Food?page=1&limit=10&search=dusto
```

### Query Parameters
- `page`: Page number for pagination (starts from 1)
- `limit`: Number of items per page (fixed at 10)
- `search`: Search query string

### Response Handling
```dart
// Handle both List and Map responses
if (rawData is List) {
  items = rawData.map((e) => ProductModel.fromJson(e)).toList();
} else if (rawData is Map) {
  // Handle nested structure with totalCategoryProduct
  items = rawData['products'].map((e) => ProductModel.fromJson(e)).toList();
  totalCategoryProduct.value = rawData['totalCategoryProduct'];
}
```

## User Experience Features

### 1. Smooth Transitions
- AppBar smoothly transitions between title and search bar
- Search icon changes to close icon when search is active

### 2. Real-time Search
- Search results update as user types
- No submit button required for better UX

### 3. Context Preservation
- Filter state is restored when search is closed
- Previous view is maintained after search exit

### 4. Visual Feedback
- Loading states for search operations
- Different empty states for search vs normal view
- Search query displayed in results header

### 5. Pagination Support
- Infinite scroll works with search results
- Shimmer loading for additional search results

## Common Issues and Solutions

### Issue 1: Search Results Not Updating
**Solution**: Ensure `onSearchChanged` is properly debounced if needed, and reactive state updates are working.

### Issue 2: Filter State Lost After Search
**Solution**: Store and restore filter state when toggling search mode.

### Issue 3: Pagination Not Working with Search
**Solution**: Update `loadMoreItems` to handle search query state.

### Issue 4: Empty State Confusion
**Solution**: Provide different empty states for search vs normal view with clear messaging.

## Testing Guidelines

### Unit Tests
```dart
testWidgets('Search toggle updates UI correctly', (tester) async {
  // Test search icon to close icon transition
  // Test AppBar title to search bar transition
});

testWidgets('Search results update on query change', (tester) async {
  // Test real-time search functionality
  // Verify API calls with correct parameters
});
```

### Integration Tests
```dart
testWidgets('End-to-end search flow', (tester) async {
  // Test complete search workflow
  // Verify pagination with search results
  // Test filter restoration after search exit
});
```

### Manual Testing Checklist
- [ ] Search icon toggles to close icon
- [ ] AppBar switches between title and search bar
- [ ] Real-time search updates results
- [ ] Empty search shows appropriate message
- [ ] Pagination works with search results
- [ ] Filter state restored after search exit
- [ ] Loading states display correctly
- [ ] Search query displayed in results header

## Performance Considerations

### 1. API Call Optimization
- Implement debouncing for search queries if needed
- Cache search results for better performance
- Use appropriate page limits for search results

### 2. Memory Management
- Dispose TextEditingController properly
- Clear search results when appropriate
- Manage reactive state subscriptions

### 3. UI Performance
- Use appropriate loading states
- Optimize list rendering for large search results
- Implement proper shimmer loading

## Future Enhancements

### 1. Search History
- Store recent search queries
- Provide search suggestions

### 2. Advanced Filters with Search
- Combine search with price filters
- Add category-specific search filters

### 3. Search Analytics
- Track search queries for analytics
- Implement search result click tracking

### 4. Voice Search
- Add voice input for search
- Speech-to-text integration

## Code Quality Standards

### 1. Naming Conventions
- `isSearchActive`: Boolean state for search mode
- `searchController`: TextEditingController for search input
- `onSearchChanged`: Method for handling search input
- `searchProducts`: API method for search functionality

### 2. Error Handling
```dart
try {
  // Search API call
} catch (error) {
  AppLoggerHelper.error('SearchProducts error', error);
  EasyLoading.showError('Failed to search products');
}
```

### 3. Logging
```dart
AppLoggerHelper.info('Searching products for: $categoryName, query: $query');
AppLoggerHelper.debug('Search API Response: ${response.responseData}');
```

This search implementation provides a professional, user-friendly search experience with proper state management, API integration, and comprehensive error handling, following the project's established patterns and conventions.