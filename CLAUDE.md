# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Flutter-based Android application called "hupier" (a Finnish word for wallet/purse), structured with Clean Architecture principles. The app appears to be a financial/wallet application focused on managing accounts, categories, and transactions.

## Tech Stack & Dependencies

### Core Dependencies
- **Flutter SDK**: ^3.44.6
- **State Management**: flutter_riverpod: ^3.3.2
- **Navigation**: go_router: ^17.2.3
- **HTTP**: dio: ^5.10.0 with retrofit: ^4.9.2
- **Local Database**: sqflite: ^2.4.2
- **JSON Serialization**: json_annotation: ^4.12.0 & json_serializable: ^6.14.0
- **Data Classes**: freezed: ^3.2.5 & freezed_annotation: ^3.1.0
- **Utility**: dartz: ^0.10.1 (for Either type), equatable: ^2.1.0, intl: ^0.20.3

### Dev Dependencies
- flutter_test, flutter_lints: ^6.0.0
- build_runner: ^2.7.1 (for code generation)
- retrofit_generator: ^10.2.7
- json_serializable: ^6.14.0

## Project Structure

```
lib/
├── core/
│   ├── database/           # Database initialization and helpers
│   ├── utils/              # Utility functions
│   └── widgets/            # Reusable UI components (AppButton, AppTextField, etc.)
├── features/
│   └── account/            # Main feature module (example feature)
│       ├── data/
│       │   ├── datasources/
│       │   │   └── local/  # Local data sources (DAO pattern)
│       │   ├── models/     # Data models (usually with json_serializable)
│       │   └── repositories/ # Repository implementations
│       ├── domain/
        │   ├── entities/   # Business entities
        │   ├── enums/      # Enums (AccountType, etc.)
        │   └── repositories/ # Repository interfaces (abstract)
        └── presentation/
            ├── pages/      # UI screens
            └── providers/  # Riverpod providers & state management
└── main.dart               # Entry point
```

## Architecture Patterns

### State Management
- Uses **Riverpod** for state management
- Providers are organized by feature (`features/account/providers/`)
- State classes often use **Freezed** for immutable state objects
- Providers follow a pattern: `[feature]/providers/[sub-feature]/[provider_name].dart`

### Data Layer
- **Local Database**: SQLite via sqflite with DAO pattern
  - Database initialization in `core/database/database_helper.dart`
  - DAOs in `features/[feature]/data/datasources/local/`
  - Repository implementations in `features/[feature]/data/repositories/`
- **Models**: Usually json_serializable/Freezeed classes in `data/models/`
- **Repositories**: Implement domain repository interfaces

### Domain Layer
- **Entities**: Pure business objects in `domain/entities/`
- **Repositories**: Abstract interfaces in `domain/repositories/`
- **Enums**: Business enums in `domain/enums/`

### Presentation Layer
- **Pages**: UI screens in `presentation/pages/`
- **Providers**: State management logic in `presentation/providers/`
- **Widgets**: Reusable UI components in `core/widgets/`
- **Routing**: Uses go_router with StatefulShellBranch for bottom navigation

### Navigation
- Uses **go_router** with StatefulShellBranch for persistent bottom navigation
- Routes defined in `lib/router/app_router.dart`
- Bottom navigation items: Home, Category, Cart, Profile (Account)

## Development Commands

### Flutter Commands
```bash
# Run the app
flutter run

# Run tests
flutter test

# Run a specific test
flutter test test/widget_test.dart

# Watch for file changes and run tests
flutter test --watch

# Build APK
flutter build apk

# Build iOS
flutter build ios

# Run flutter analyzer
flutter analyze

# Format code
flutter format .

# Generate code (for json_serializable, freezed, retrofit)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch for file changes and regenerate code
flutter pub run build_runner watch
```

### Common Development Tasks

#### 1. Working with Riverpod Providers
Providers are typically organized as:
```
features/[feature]/presentation/providers/[sub-feature]/
```

Example pattern:
```dart
// State definition
@freezed
class AccountState with _$AccountState {
  const factory AccountState.loading() = _Loading;
  const factory AccountState.success(List<Account> accounts) = _Success;
  const factory AccountState.error(String message) = _Error;
}

// State notifier
class AccountNotifier extends StateNotifier<AccountState> {
  // ... implementation
}

// Provider
final accountNotifierProvider = StateNotifierProvider<AccountNotifier, AccountState>((ref) {
  return AccountNotifier(ref.read(accountRepositoryProvider));
});
```

#### 2. Working with Database (sqflite + DAO)
Database setup in `core/database/database_helper.dart`:
- Singleton database instance
- Table creation in `onCreate`

DAO pattern in `features/[feature]/data/datasources/local/`:
- Define table constants in `_table.dart` files
- DAO classes with CRUD operations using sqflite
- Repository implementations use these DAOs

#### 3. Working with Models & JSON Serialization
Models typically use:
- `@freezed` for immutable data classes
- `@JsonSerializable()` for JSON serialization
- Factory methods for JSON conversion

Example:
```dart
@freezed
class AccountModel with _$AccountModel {
  const factory AccountModel({
    required int id,
    required String name,
    required double balance,
    required AccountType type,
  }) = _AccountModel;

  factory AccountModel.fromJson(Map<String, dynamic> json) =>
      _$AccountModelFromJson(json);
}
```

#### 4. Adding New Features
1. Create feature directory: `lib/features/[feature_name]/`
2. Follow the existing structure:
   - `data/` (datasources, models, repositories)
   - `domain/` (entities, enums, repository interfaces)
   - `presentation/` (pages, providers)
3. Register providers in the feature's providers file
4. Add routes to `lib/router/app_router.dart` if needed

## Code Quality & Standards

### Formatting
- Uses standard Dart formatting via `flutter format`
- Follows Flutter/Dart conventions

### Architecture Guidelines
- Keep business logic in domain layer
- Keep UI logic in presentation layer
- Keep data access logic in data layer
- Dependencies flow inward: presentation → domain ← data

### State Management
- Prefer Riverpod providers over setState
- Use Freezed for immutable state objects
- Handle loading/error states explicitly in UI

### Navigation
- Use go_router for navigation
- Prefer named routes defined in app_router.dart
- Use context.go() or context.push() for navigation

## Testing

### Unit Tests
- Located in `test/` directory
- Use `flutter_test` package
- Mock dependencies using Mockito or manual mocks

### Widget Tests
- Use `WidgetTester` for UI testing
- Follow patterns in existing `test/widget_test.dart`

## Common Issues & Troubleshooting

### Code Generation
If you get errors about missing `.freezed.dart` or `.g.dart` files:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Database Issues
- Database file is located in app documents directory
- To reset database during development, uninstall the app
- Check database_helper.dart for table schema

### Build Issues
- Ensure Flutter SDK is ^3.12.2
- Run `flutter pub get` after changing pubspec.yaml
- For iOS deployment, ensure Xcode is up to date

## Repository Structure Notes

The account feature serves as a template for other features:
- Each feature should be self-contained
- Shared widgets go in `core/widgets/`
- Shared utilities go in `core/utils/`
- Shared database helpers go in `core/database/`

When adding new features (like transactions, categories, etc.), follow the same pattern as the account feature.