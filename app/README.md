# Flutter Clean Architecture App

A Flutter application built with Clean Architecture principles, feature-first organization, and flutter_bloc for state management.

## Architecture

This project follows Clean Architecture with a feature-first approach:

- **Presentation Layer**: UI components, Blocs, and view models
- **Domain Layer**: Business logic, entities, and use cases
- **Data Layer**: Repository implementations, data sources, and models

## Project Structure

```
lib/
├── core/                          # Shared/common code
│   ├── error/                     # Error handling, failures
│   ├── network/                   # Network utilities
│   ├── utils/                     # Utility functions
│   └── widgets/                   # Reusable widgets
├── features/                      # All app features
│   └── [feature_name]/
│       ├── data/                  # Data layer
│       ├── domain/                # Domain layer
│       └── presentation/          # Presentation layer
├── injection_container.dart       # Dependency injection setup
└── main.dart                      # App entry point
```

## Tech Stack

- **State Management**: flutter_bloc
- **Dependency Injection**: GetIt
- **Functional Programming**: Dartz
- **Code Generation**: Freezed, json_serializable
- **Network**: Dio
- **Local Storage**: SharedPreferences
- **Testing**: Mockito, bloc_test

## Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)

### Installation

1. Install dependencies:
```bash
flutter pub get
```

2. Generate code:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. Run the app:
```bash
flutter run
```

## Development

### Adding a New Feature

1. Create feature directory structure:
```
features/my_feature/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── bloc/
    ├── pages/
    └── widgets/
```

2. Implement domain layer (entities, repository interfaces, use cases)
3. Implement data layer (models, data sources, repository implementations)
4. Implement presentation layer (blocs, pages, widgets)
5. Register dependencies in `injection_container.dart`

### Code Generation

Run code generation when you modify Freezed or json_serializable annotated classes:

```bash
flutter pub run build_runner watch
```

### Testing

Run tests:
```bash
flutter test
```

## Best Practices

- Follow Clean Architecture principles
- Use Bloc for complex state management, Cubit for simple cases
- Implement proper error handling with Either<Failure, Success>
- Write unit tests for business logic
- Keep widgets small and focused
- Use const constructors where possible
- Follow the project's lint rules

## License

This project is a template for Flutter applications following best practices.
