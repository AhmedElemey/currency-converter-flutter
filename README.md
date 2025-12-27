# Currency Converter App

A Flutter application for currency conversion with support for viewing supported currencies, converting between currencies, and viewing historical exchange rate data.

## Features

1. **Supported Currencies List**: View all supported currencies with their country flags. Data is cached locally after the first API request for offline access.
2. **Currency Converter**: Convert between any two currencies with real-time exchange rates.
3. **Historical Data**: View exchange rate history for the last 7 days for any currency pair.

## API Used

- **Currency API**: [ExchangeRate-API.com](https://www.exchangerate-api.com/) (v4 - Free Tier)
  - **Base URL**: `https://api.exchangerate-api.com/v4`
  - **Features**: 
    - Supports 166+ currencies (including EGP, SAR, and many Middle Eastern currencies)
    - No API key required for basic usage
    - Free tier with generous rate limits
    - Real-time exchange rates
    - Historical data support
  - **Documentation**: https://www.exchangerate-api.com/docs/free
- **Flag Icons**: [FlagCDN](https://flagcdn.com/)
  - Used for displaying country flags with currency information

## Build Instructions

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK (3.9.2 or higher)
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio (recommended IDE)

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd my_new_flutter_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (for JSON serialization and dependency injection)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Running Tests

```bash
flutter test
```

### Building for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Architecture

### Design Pattern: Clean Architecture

This app follows **Clean Architecture** principles, which provides:

1. **Separation of Concerns**: The app is divided into three main layers:
   - **Domain Layer**: Contains business logic, entities, and use cases (independent of frameworks)
   - **Data Layer**: Handles data sources (remote and local), models, and repository implementations
   - **Presentation Layer**: Contains UI components, BLoC for state management, and pages

2. **Dependency Rule**: Dependencies point inward - outer layers depend on inner layers, but not vice versa.

3. **Testability**: Each layer can be tested independently, making unit testing straightforward.

4. **Maintainability**: Changes in one layer don't affect others, making the codebase easier to maintain and extend.

5. **Scalability**: New features can be added by following the same architectural pattern.

**Why Clean Architecture?**
- Ensures the business logic remains independent of UI and data sources
- Makes the codebase testable and maintainable
- Facilitates team collaboration by clear separation of responsibilities
- Allows easy swapping of data sources or UI frameworks without affecting business logic

### State Management: BLoC Pattern

The app uses the **BLoC (Business Logic Component) pattern** for state management:

- **Separation of UI and Business Logic**: UI components are decoupled from business logic
- **Reactive Programming**: Uses streams for state changes, making the app reactive
- **Testability**: BLoC logic can be tested independently of UI
- **Predictable State Management**: Clear flow of events → states

### UI Framework: Google Material Design

The app utilizes **Google's Material Design 3** components throughout:

- **MaterialApp**: Main app wrapper with Material Design theme
- **Scaffold**: Base structure for all pages with AppBar and body
- **Material Components**: Cards, TextFields, Buttons, Icons, BottomNavigationBar
- **Material 3**: Uses the latest Material Design 3 with `useMaterial3: true`
- **Theme**: Custom color scheme based on Material Design principles
- **Consistency**: All UI elements follow Material Design guidelines for a cohesive user experience

**Why Material Design?**
- Provides a consistent, modern UI across all platforms
- Built-in accessibility features
- Extensive widget library reducing development time
- Follows Google's design guidelines for better UX
- Well-documented and widely supported

## Libraries Used

### 1. Image Loader: `cached_network_image` (v3.3.1)

**Why this library?**
- **Performance**: Automatically caches images, reducing network requests and improving load times
- **Offline Support**: Cached images are available even when offline
- **Memory Management**: Efficiently manages image memory, preventing memory leaks
- **Placeholder & Error Handling**: Built-in support for loading placeholders and error widgets
- **Flag Loading**: Perfect for loading country flags from the CDN with proper caching

### 2. Database: `sqflite` (v2.3.2)

**Why SQLite?**
- **Local Storage**: Provides persistent local storage for currency data and historical records
- **Offline Functionality**: Enables the app to work offline by caching API responses
- **Performance**: Fast read/write operations for local data access
- **Reliability**: Battle-tested database solution used in millions of apps
- **Lightweight**: Minimal overhead, perfect for mobile applications
- **SQL Support**: Familiar SQL syntax for complex queries if needed in the future

**Alternative Considered**: Hive
- Chose SQLite for better query capabilities and more control over data structure
- SQLite provides better support for relational data if needed in future features

### 3. Dependency Injection: `get_it` (v7.7.0) + `injectable` (v2.4.1)

**Why get_it + injectable?**
- **Code Generation**: Injectable generates boilerplate code, reducing manual setup
- **Type Safety**: Compile-time checking ensures all dependencies are properly registered
- **Performance**: get_it is one of the fastest DI solutions for Dart
- **Simplicity**: Easy to use and understand, with minimal runtime overhead
- **Testability**: Easy to mock dependencies for testing

### 4. HTTP Client: `dio` (v5.4.1)

**Why Dio?**
- **Feature Rich**: Built-in interceptors, request/response transformers, and error handling
- **Better than http package**: More features and better error handling
- **Cancel Requests**: Ability to cancel requests, useful for search functionality
- **Timeouts**: Built-in timeout configuration
- **Interceptors**: Easy to add logging, authentication, etc.

### 5. State Management: `flutter_bloc` (v8.1.6)

**Why BLoC?**
- **Separation of Concerns**: Clear separation between UI and business logic
- **Testability**: Easy to test business logic independently
- **Reactive**: Stream-based architecture for reactive programming
- **Predictable**: Clear event → state flow
- **Scalability**: Works well for large applications

### 6. JSON Serialization: `json_annotation` + `json_serializable`

**Why code generation?**
- **Type Safety**: Compile-time checking for JSON serialization
- **Less Boilerplate**: Reduces manual JSON parsing code
- **Maintainability**: Changes to models automatically update serialization code

## Project Structure

```
lib/
├── core/
│   ├── constants/          # API constants, database constants
│   ├── errors/             # Failure classes
│   ├── injection/          # Dependency injection setup
│   ├── usecases/           # Base use case class
│   └── utils/              # Result wrapper, utilities
├── features/
│   └── currency/
│       ├── data/           # Data layer
│       │   ├── datasources/    # Remote and local data sources
│       │   ├── models/         # Data models (extend entities)
│       │   └── repositories/   # Repository implementations
│       ├── domain/         # Domain layer
│       │   ├── entities/       # Business entities
│       │   ├── repositories/   # Repository interfaces
│       │   └── usecases/       # Business use cases
│       └── presentation/   # Presentation layer
│           ├── bloc/           # BLoC for state management
│           ├── pages/          # UI screens
│           └── widgets/        # Reusable widgets
└── main.dart              # App entry point
```

## Testing

The app includes comprehensive unit tests for:

### API Integration Tests
- **Location**: `test/features/currency/data/datasources/currency_remote_data_source_test.dart`
- **Coverage**: 
  - Successful API calls for fetching currencies
  - Successful API calls for currency conversion
  - Error handling (ServerFailure, NetworkFailure)
  - Network exception handling

### Business Logic Tests
- **Location**: `test/features/currency/domain/usecases/`
- **Coverage**:
  - `get_currencies_test.dart`: Tests GetCurrencies use case
  - `convert_currency_test.dart`: Tests ConvertCurrency use case
  - All use cases are tested with mocked repositories

### State Management Tests (BLoC)
- **Location**: `test/features/currency/presentation/bloc/currency_list_bloc_test.dart`
- **Coverage**:
  - Initial state verification
  - Loading and success states
  - Error state handling
  - Event handling

Run all tests with:
```bash
flutter test
```

Run tests with coverage:
```bash
flutter test --coverage
```

## Future Enhancements

- Add more currency pairs for historical data
- Implement currency favorites
- Add currency conversion history
- Support for more date ranges in historical data
- Dark mode support
- Multi-language support

## License

This project is open source and available for educational purposes.
