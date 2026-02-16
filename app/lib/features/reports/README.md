# Reports Feature - Data Layer

This directory contains the complete data layer implementation for the Weekly Reports feature.

## Structure

```
reports/
├── data/
│   ├── datasources/
│   │   └── reports_remote_data_source.dart    # API client for reports endpoints
│   ├── models/                                 # Freezed data models with JSON serialization
│   │   ├── weekly_report_model.dart
│   │   ├── win_model.dart
│   │   ├── upcoming_item_model.dart
│   │   ├── attention_item_model.dart
│   │   ├── weekly_stats_model.dart
│   │   ├── reports_daily_stats_model.dart
│   │   └── detailed_breakdown_model.dart
│   └── repositories/
│       └── reports_repository_impl.dart        # Repository implementation with error handling
└── domain/
    ├── entities/                               # Domain entities (Equatable)
    │   ├── weekly_report.dart
    │   ├── win.dart
    │   ├── upcoming_item.dart
    │   ├── attention_item.dart
    │   ├── weekly_stats.dart
    │   ├── daily_stats.dart
    │   └── detailed_breakdown.dart
    └── repositories/
        └── reports_repository.dart             # Repository interface

```

## Data Models

All models use the Freezed pattern for immutability and include:
- JSON serialization/deserialization
- `toDomain()` method to convert to domain entities
- Copy-with functionality
- Equality comparison

### WeeklyReportModel
Main model containing the complete weekly report with:
- Report metadata (id, child_id, week, dates)
- List of wins (achievements)
- Activity summary (WeeklyStats)
- What's next (upcoming items)
- Items needing attention
- Detailed breakdown

### WinModel
Weekly achievement/milestone:
- type: "objective_mastered", "skill_level_up", "consistent_practice"
- title, description, icon, date

### UpcomingItemModel
Future learning items:
- type: "objective", "skill", "milestone"
- title, description
- estimatedDate, etaSessions

### AttentionItemModel
Items needing parent attention:
- type: "misconception", "low_engagement", "stuck_objective"
- severity: "low", "medium", "high"
- title, description
- relatedId, actionUrl

### WeeklyStatsModel & DailyStatsModel
Statistics aggregation:
- Session counts and duration
- Skills practiced and objectives completed
- Average energy level
- Daily breakdown (for weekly stats)

### DetailedBreakdownModel
Detailed data:
- List of session summaries
- Skill breakdown (dynamic map)
- Track progress (dynamic map)

## Data Source

### ReportsRemoteDataSource
API client for reports endpoints:

```dart
// Get weekly report for specific week
Future<WeeklyReportModel> getWeeklyReport(String childId, String week);

// List historical reports (simplified)
Future<List<Map<String, dynamic>>> listWeeklyReports(
  String childId, {
  int limit = 12,
});

// Export report as PDF
Future<Map<String, dynamic>> exportWeeklyReport(String childId, String week);
```

### API Endpoints
- GET `/api/v1/analytics/children/{child_id}/weekly-report?week={week}`
- GET `/api/v1/analytics/children/{child_id}/weekly-reports?limit={limit}`
- POST `/api/v1/analytics/children/{child_id}/weekly-report/{week}/export`

Week format: ISO week format (e.g., "2025-W07")

## Repository

### ReportsRepository (Interface)
Clean architecture repository interface with Either<Failure, T> return types.

### ReportsRepositoryImpl
Implementation with:
- Network connectivity check
- Error handling (ServerException → ServerFailure)
- Model to domain entity conversion

## Usage Example

```dart
// Dependency injection setup
final apiClient = ApiClient(authInterceptor: authInterceptor);
final networkInfo = NetworkInfoImpl(connectionChecker);
final remoteDataSource = ReportsRemoteDataSourceImpl(apiClient: apiClient);
final repository = ReportsRepositoryImpl(
  remoteDataSource: remoteDataSource,
  networkInfo: networkInfo,
);

// Get weekly report
final result = await repository.getWeeklyReport('child_123', '2025-W07');
result.fold(
  (failure) => print('Error: ${failure.message}'),
  (report) => print('Report loaded: ${report.reportId}'),
);

// List reports
final listResult = await repository.listWeeklyReports('child_123', limit: 10);
listResult.fold(
  (failure) => print('Error: ${failure.message}'),
  (reports) => print('Found ${reports.length} reports'),
);
```

## Backend Schema Reference

Based on `/backend/app/schemas/analytics.py`:
- `WeeklyReport` (lines 247-260)
- `Win` (lines 202-209)
- `UpcomingItem` (lines 211-218)
- `AttentionItem` (lines 220-228)
- `WeeklyStats` (lines 230-238)
- `DailyStats` (lines 69-76)
- `DetailedBreakdown` (lines 240-245)

## Code Generation

After modifying models, run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `*.freezed.dart` - Freezed code (immutability, copy-with, etc.)
- `*.g.dart` - JSON serialization code
