# Settings Feature

This feature implements comprehensive settings functionality for the IDMO Adventure app, including:

- **Profile Settings**: Manage parent account information
- **Children Management**: Add, edit, and remove child profiles
- **Privacy Settings**: Control data collection and retention preferences
- **Security Settings**: Password management and session control
- **Help & Support**: FAQ, contact support, and tutorials

## Architecture

The feature follows clean architecture with three layers:

### Domain Layer (`domain/`)
- **entities/**: Core business objects (ParentProfile, PrivacySettings, etc.)
- **repositories/**: Abstract repository interfaces
- **usecases/**: Business logic use cases

### Data Layer (`data/`)
- **datasources/**: Remote (API) and local (cache) data sources
- **models/**: Data models with JSON serialization
- **repositories/**: Repository implementations with local-first caching

### Presentation Layer (`presentation/`)
- **bloc/**: BLoC state management for each settings section
- **screens/**: UI screens for each settings section
- **widgets/**: Reusable UI components

## Shared Widgets

The feature includes reusable widgets for consistent UI:

- **SettingsTile**: List tile with icon, title, subtitle, and chevron
- **SettingsSectionHeader**: Section header with consistent styling
- **LoadingOverlay**: Semi-transparent loading indicator overlay
- **ConfirmationDialog**: Reusable confirmation dialog for destructive actions

## Dependency Injection

All dependencies are registered in `injection_container.dart` following the pattern:
1. Data sources (remote and local)
2. Repositories
3. Use cases
4. BLoCs (as factories for fresh instances)

## Testing

The feature uses a dual testing approach:
- **Unit tests**: Specific examples and edge cases
- **Property-based tests**: Universal properties across all inputs

See the spec files in `.kiro/specs/settings-sections/` for detailed requirements and design.
