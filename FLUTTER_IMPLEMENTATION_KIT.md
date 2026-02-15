# Flutter Implementation Kit

**Purpose**: Complete templates and examples for implementing all 25+ screens efficiently

---

## Quick Start

### 1. Add Dependencies

```yaml
# pubspec.yaml
dependencies:
  # State Management
  flutter_riverpod: ^2.5.1

  # Navigation
  go_router: ^14.2.0

  # Data Models
  freezed_annotation: ^2.4.1
  json_annotation: ^4.9.0

  # Charts
  fl_chart: ^0.68.0

  # UI
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0

  # Utilities
  intl: ^0.19.0
  timeago: ^3.6.1

dev_dependencies:
  freezed: ^2.5.2
  json_serializable: ^6.8.0
  build_runner: ^2.4.9
```

### 2. Run Code Generation

```bash
cd app
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## File Templates

### Template 1: Data Model (Freezed)

```dart
// lib/features/{feature}/data/models/{name}_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/{name}.dart';

part '{name}_model.freezed.dart';
part '{name}_model.g.dart';

@freezed
class {Name}Model with _${Name}Model {
  const factory {Name}Model({
    required String id,
    required String name,
    // Add fields from backend API response
  }) = _{Name}Model;

  factory {Name}Model.fromJson(Map<String, dynamic> json) =>
      _${Name}ModelFromJson(json);

  const {Name}Model._();

  {Name} toDomain() => {Name}(
        id: id,
        name: name,
        // Map to domain entity
      );
}
```

### Template 2: Domain Entity

```dart
// lib/features/{feature}/domain/entities/{name}.dart
import 'package:equatable/equatable.dart';

class {Name} extends Equatable {
  final String id;
  final String name;
  // Add fields

  const {Name}({
    required this.id,
    required this.name,
    // Add fields
  });

  @override
  List<Object?> get props => [id, name /* Add fields */];
}
```

### Template 3: Remote Data Source

```dart
// lib/features/{feature}/data/datasources/{feature}_remote_data_source.dart
import '../../../../core/api/api_client.dart';
import '../models/{name}_model.dart';

abstract class {Feature}RemoteDataSource {
  Future<{Name}Model> get{Name}(String id);
  Future<List<{Name}Model>> list{Names}();
}

class {Feature}RemoteDataSourceImpl implements {Feature}RemoteDataSource {
  final ApiClient apiClient;

  {Feature}RemoteDataSourceImpl({required this.apiClient});

  @override
  Future<{Name}Model> get{Name}(String id) async {
    final response = await apiClient.get('/api/v1/{endpoint}/$id');
    return {Name}Model.fromJson(response.data);
  }

  @override
  Future<List<{Name}Model>> list{Names}() async {
    final response = await apiClient.get('/api/v1/{endpoint}');
    return (response.data['items'] as List)
        .map((json) => {Name}Model.fromJson(json))
        .toList();
  }
}
```

### Template 4: Repository

```dart
// lib/features/{feature}/data/repositories/{feature}_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/{name}.dart';
import '../../domain/repositories/{feature}_repository.dart';
import '../datasources/{feature}_remote_data_source.dart';

class {Feature}RepositoryImpl implements {Feature}Repository {
  final {Feature}RemoteDataSource remoteDataSource;

  {Feature}RepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, {Name}>> get{Name}(String id) async {
    try {
      final model = await remoteDataSource.get{Name}(id);
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<{Name}>>> list{Names}() async {
    try {
      final models = await remoteDataSource.list{Names}();
      return Right(models.map((m) => m.toDomain()).toList());
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
```

### Template 5: Use Case

```dart
// lib/features/{feature}/domain/usecases/get_{name}.dart
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/{name}.dart';
import '../repositories/{feature}_repository.dart';

class Get{Name} implements UseCase<{Name}, String> {
  final {Feature}Repository repository;

  Get{Name}(this.repository);

  @override
  Future<Either<Failure, {Name}>> call(String id) async {
    return await repository.get{Name}(id);
  }
}
```

### Template 6: Riverpod Provider

```dart
// lib/features/{feature}/presentation/providers/{name}_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/{name}.dart';
import '../../domain/usecases/get_{name}.dart';

final {name}Provider = FutureProvider.family<{Name}, String>((ref, id) async {
  final useCase = ref.read(get{Name}UseCaseProvider);
  final result = await useCase(id);

  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});

// Use case provider
final get{Name}UseCaseProvider = Provider<Get{Name}>((ref) {
  return Get{Name}(ref.read({feature}RepositoryProvider));
});
```

### Template 7: Screen

```dart
// lib/features/{feature}/presentation/screens/{name}_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/{name}_provider.dart';
import '../widgets/{name}_widget.dart';

class {Name}Screen extends ConsumerWidget {
  final String id;

  const {Name}Screen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch({name}Provider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('{Title}')),
      body: asyncData.when(
        data: (data) => {Name}Widget(data: data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }
}
```

### Template 8: Widget

```dart
// lib/features/{feature}/presentation/widgets/{name}_widget.dart
import 'package:flutter/material.dart';
import '../../domain/entities/{name}.dart';

class {Name}Widget extends StatelessWidget {
  final {Name} data;

  const {Name}Widget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(data.name),
        subtitle: Text(data.id),
        // Add more UI
      ),
    );
  }
}
```

---

## Complete File Checklist

### Dashboard Feature (20 files)

#### Data Layer
- [ ] `data/models/daily_summary_model.dart`
- [ ] `data/models/session_summary_model.dart`
- [ ] `data/models/highlight_model.dart`
- [ ] `data/models/key_moment_model.dart`
- [ ] `data/models/daily_stats_model.dart`
- [ ] `data/models/skill_progress_model.dart`
- [ ] `data/models/academic_snapshot_model.dart`
- [ ] `data/datasources/dashboard_remote_data_source.dart`
- [ ] `data/repositories/dashboard_repository_impl.dart`

#### Domain Layer
- [ ] `domain/entities/daily_summary.dart`
- [ ] `domain/entities/session_summary.dart`
- [ ] `domain/entities/highlight.dart`
- [ ] `domain/entities/key_moment.dart`
- [ ] `domain/entities/daily_stats.dart`
- [ ] `domain/repositories/dashboard_repository.dart`
- [ ] `domain/usecases/get_daily_summary.dart`
- [ ] `domain/usecases/get_session_detail.dart`

#### Presentation Layer
- [ ] `presentation/providers/dashboard_provider.dart`
- [ ] `presentation/screens/daily_feed_screen.dart`
- [ ] `presentation/screens/session_detail_screen.dart`
- [ ] `presentation/widgets/session_card.dart`
- [ ] `presentation/widgets/highlight_card.dart`
- [ ] `presentation/widgets/stats_card.dart`

### Analytics Feature (25 files)
[Similar structure with cognitive skills, misconceptions, track progress]

### Tracks Feature (20 files)
[Similar structure with track browsing, assignment]

### Reports Feature (15 files)
[Similar structure with weekly reports]

### Notifications Feature (15 files)
[Similar structure with notifications]

---

## Implementation Script

Create this bash script to generate boilerplate:

```bash
#!/bin/bash
# generate_feature.sh

FEATURE=$1
ENTITIES=$2

# Create feature structure
mkdir -p lib/features/$FEATURE/{data/{models,datasources,repositories},domain/{entities,repositories,usecases},presentation/{providers,screens,widgets}}

echo "Created feature structure for $FEATURE"
echo "Now add your entities and run: flutter pub run build_runner build"
```

Usage:
```bash
./generate_feature.sh dashboard "DailySummary SessionSummary Highlight"
./generate_feature.sh analytics "CognitiveSkills SkillDetail Misconception"
```

---

## Step-by-Step Implementation Guide

### Day 1-2: Dashboard Feature
1. Create all 7 models (use Template 1)
2. Run `build_runner` to generate freezed/json code
3. Create data source with 4 API methods
4. Create repository implementation
5. Create 3 screens
6. Test end-to-end

### Day 3-4: Analytics Feature
1. Follow same pattern as Dashboard
2. Add RadarChartWidget for cognitive skills
3. Create 7 screens
4. Test end-to-end

### Day 5-6: Tracks Feature
1. Follow same pattern
2. Add filter chips for browsing
3. Create 5 screens
4. Test end-to-end

### Day 7: Reports Feature
1. Follow same pattern
2. Create weekly report screen with sections
3. Test PDF export integration

### Day 8: Notifications Feature
1. Follow same pattern
2. Add notification preferences screen
3. Test notifications

### Day 9: Navigation & Polish
1. Set up GoRouter with bottom nav
2. Add child switcher
3. Error handling and loading states
4. Polish UI

### Day 10: Testing & Bug Fixes
1. Integration tests
2. Fix bugs
3. Performance optimization
4. Final polish

---

## API Endpoints Reference

### Dashboard APIs
```dart
GET /api/v1/children/{child_id}/daily-summary?date={date}
GET /api/v1/children/{child_id}/sessions/{session_id}/summary
GET /api/v1/children/{child_id}/highlights?days=7
GET /api/v1/children/{child_id}/sessions?character_id={id}&start_date={date}
```

### Analytics APIs
```dart
GET /api/v1/children/{child_id}/cognitive-skills/overview
GET /api/v1/children/{child_id}/cognitive-skills/{skill_id}/detail
GET /api/v1/children/{child_id}/misconceptions?status={status}
GET /api/v1/children/{child_id}/misconceptions/{id}
PATCH /api/v1/children/{child_id}/misconceptions/{id}
```

### Reports APIs
```dart
GET /api/v1/children/{child_id}/weekly-report?week={ISO-week}
GET /api/v1/children/{child_id}/weekly-reports?limit=12
POST /api/v1/children/{child_id}/weekly-report/{week}/export
```

### Notifications APIs
```dart
GET /api/v1/parents/{parent_id}/notification-preferences
PUT /api/v1/parents/{parent_id}/notification-preferences
GET /api/v1/parents/{parent_id}/notifications?limit=50
PATCH /api/v1/parents/{parent_id}/notifications/{id}/read
```

---

## Common Widgets Library

Create these reusable widgets once, use everywhere:

```dart
// lib/core/widgets/
- loading_widget.dart
- error_widget.dart
- empty_state_widget.dart
- refresh_indicator_wrapper.dart
- card_wrapper.dart
- section_header.dart
- stat_tile.dart
- icon_badge.dart
```

---

## Next Steps

1. **Run setup**: Add dependencies, run build_runner
2. **Create one feature**: Use templates to create Dashboard completely
3. **Test it works**: Verify API integration, navigation, state management
4. **Replicate pattern**: Create remaining 4 features following same structure
5. **Polish**: Add navigation, error handling, loading states
6. **Test**: Integration tests, fix bugs

**Estimated Time**: 8-10 days with templates (vs 4 weeks from scratch)

This kit provides everything needed to implement all 25+ screens efficiently!
