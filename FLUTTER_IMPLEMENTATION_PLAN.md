# Flutter Parent Dashboard Implementation Plan

**Status**: Ready for implementation
**Scope**: 25+ screens across 5 feature modules
**Estimate**: 4 weeks full-time
**Backend APIs**: 22 endpoints (all ready)

---

## Architecture Overview

**Pattern**: Clean Architecture (data → domain → presentation)
**State Management**: Riverpod (to be added)
**HTTP Client**: Dio (existing ApiClient)
**Navigation**: GoRouter (to be added)
**Charts**: fl_chart package

---

## Feature Modules Structure

```
lib/features/
├── dashboard/           # Home tab - Daily feed
│   ├── data/
│   │   ├── models/
│   │   │   ├── daily_summary_model.dart
│   │   │   ├── session_summary_model.dart
│   │   │   └── highlight_model.dart
│   │   ├── datasources/
│   │   │   └── dashboard_remote_data_source.dart
│   │   └── repositories/
│   │       └── dashboard_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── daily_summary.dart
│   │   │   ├── session_summary.dart
│   │   │   └── highlight.dart
│   │   ├── repositories/
│   │   │   └── dashboard_repository.dart
│   │   └── usecases/
│   │       ├── get_daily_summary.dart
│   │       └── get_session_detail.dart
│   └── presentation/
│       ├── providers/
│       │   └── dashboard_provider.dart
│       ├── screens/
│       │   ├── daily_feed_screen.dart
│       │   ├── session_detail_screen.dart
│       │   └── highlights_screen.dart
│       └── widgets/
│           ├── session_card.dart
│           ├── highlight_card.dart
│           └── stats_card.dart
│
├── analytics/           # Progress tab - Skills & Tracks
│   ├── data/
│   │   ├── models/
│   │   │   ├── cognitive_skills_overview_model.dart
│   │   │   ├── skill_detail_model.dart
│   │   │   ├── track_assignment_model.dart
│   │   │   └── misconception_model.dart
│   │   ├── datasources/
│   │   │   └── analytics_remote_data_source.dart
│   │   └── repositories/
│   │       └── analytics_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── usecases/
│   │       ├── get_cognitive_skills_overview.dart
│   │       ├── get_skill_detail.dart
│   │       └── get_track_progress.dart
│   └── presentation/
│       ├── providers/
│       ├── screens/
│       │   ├── skills_overview_screen.dart
│       │   ├── skill_detail_screen.dart
│       │   ├── tracks_progress_screen.dart
│       │   ├── track_detail_screen.dart
│       │   └── misconception_detail_screen.dart
│       └── widgets/
│           ├── radar_chart_widget.dart
│           ├── skill_card.dart
│           ├── progress_bar_widget.dart
│           └── objective_list_item.dart
│
├── tracks/              # Tracks tab - Browse & Assign
│   ├── data/
│   │   ├── models/
│   │   │   ├── learning_track_model.dart
│   │   │   └── track_filters_model.dart
│   │   ├── datasources/
│   │   │   └── tracks_remote_data_source.dart
│   │   └── repositories/
│   │       └── tracks_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── usecases/
│   │       ├── browse_tracks.dart
│   │       ├── assign_track.dart
│   │       └── manage_track_assignment.dart
│   └── presentation/
│       ├── providers/
│       ├── screens/
│       │   ├── tracks_library_screen.dart
│       │   ├── track_detail_screen.dart
│       │   └── track_assignment_flow_screen.dart
│       └── widgets/
│           ├── track_card.dart
│           ├── filter_chips.dart
│           └── objective_preview.dart
│
├── reports/             # Weekly reports
│   ├── data/
│   │   ├── models/
│   │   │   ├── weekly_report_model.dart
│   │   │   └── win_model.dart
│   │   ├── datasources/
│   │   │   └── reports_remote_data_source.dart
│   │   └── repositories/
│   │       └── reports_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   ├── repositories/
│   │   └── usecases/
│   │       └── get_weekly_report.dart
│   └── presentation/
│       ├── providers/
│       ├── screens/
│       │   └── weekly_report_screen.dart
│       └── widgets/
│           ├── wins_section.dart
│           ├── stats_section.dart
│           └── whats_next_section.dart
│
└── notifications/       # Notifications & Settings
    ├── data/
    │   ├── models/
    │   │   ├── notification_model.dart
    │   │   └── notification_preferences_model.dart
    │   ├── datasources/
    │   │   └── notifications_remote_data_source.dart
    │   └── repositories/
    │       └── notifications_repository_impl.dart
    ├── domain/
    │   ├── entities/
    │   ├── repositories/
    │   └── usecases/
    │       ├── get_notifications.dart
    │       └── update_preferences.dart
    └── presentation/
        ├── providers/
        ├── screens/
        │   ├── notifications_screen.dart
        │   ├── notification_preferences_screen.dart
        │   └── settings_screen.dart
        └── widgets/
            └── notification_card.dart
```

---

## Data Models (28 total)

### Core Models
1. **DailySummaryModel** - Daily overview with sessions, highlights, stats
2. **SessionSummaryModel** - AI-generated summary, key moments, skills
3. **HighlightModel** - Achievement/insight with icon and timestamp
4. **KeyMomentModel** - Breakthrough, question, or struggle
5. **SkillProgressModel** - Skill demonstrations in session

### Cognitive Skills Models
6. **CognitiveSkillsOverviewModel** - All 15 skills with radar chart data
7. **CognitiveSkillSummaryModel** - Individual skill summary
8. **SkillDetailModel** - Detailed skill view with history
9. **RadarDataPointModel** - Data point for radar chart
10. **AssessmentSummaryModel** - Assessment record
11. **SkillExampleModel** - Example of skill demonstration
12. **LevelChangeModel** - Skill level progression

### Academic Models
13. **TrackAssignmentModel** - Track assignment with progress
14. **ObjectiveProgressModel** - Progress per objective
15. **AcademicSnapshotModel** - Academic progress in session

### Misconception Models
16. **MisconceptionModel** - Learning misconception record
17. **ConversationSnippetModel** - Evidence with turns
18. **AgentCorrectionModel** - How agent corrected

### Weekly Report Models
19. **WeeklyReportModel** - Complete weekly summary
20. **WinModel** - Achievement/milestone
21. **UpcomingItemModel** - What's next
22. **AttentionItemModel** - Needs parent attention
23. **WeeklyStatsModel** - Weekly statistics
24. **DetailedBreakdownModel** - Detailed report data

### Notification Models
25. **NotificationModel** - Notification record
26. **NotificationPreferencesModel** - Parent preferences

### Session Continuity
27. **LatestSessionModel** - Latest session for continuity

### Stats Models
28. **DailyStatsModel** - Daily statistics

---

## API Client Extensions

### AnalyticsRemoteDataSource (8 endpoints)
```dart
abstract class AnalyticsRemoteDataSource {
  // Daily & Session
  Future<DailySummaryModel> getDailySummary(String childId, {DateTime? date});
  Future<SessionSummaryModel> getSessionSummary(String childId, String sessionId);
  Future<List<HighlightModel>> getHighlights(String childId, {int days = 7});
  Future<List<SessionSummaryModel>> listSessions(String childId, {
    String? characterId,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
  });

  // Cognitive Skills
  Future<CognitiveSkillsOverviewModel> getCognitiveSkillsOverview(String childId);
  Future<SkillDetailModel> getSkillDetail(String childId, String skillId);

  // Session Continuity
  Future<LatestSessionModel?> getLatestSession(String childId, {String? characterId});

  // Misconceptions
  Future<List<MisconceptionModel>> getMisconceptions(String childId, {
    String? status,
    String? trackId,
    int limit = 50,
  });
  Future<MisconceptionModel> getMisconceptionDetail(String childId, String misconceptionId);
  Future<MisconceptionModel> markMisconceptionReviewed(
    String childId,
    String misconceptionId, {
    String? parentNotes,
  });
}
```

### ReportsRemoteDataSource (3 endpoints)
```dart
abstract class ReportsRemoteDataSource {
  Future<WeeklyReportModel> getWeeklyReport(String childId, String week);
  Future<List<dynamic>> listWeeklyReports(String childId, {int limit = 12});
  Future<Map<String, dynamic>> exportWeeklyReport(String childId, String week);
}
```

### NotificationsRemoteDataSource (4 endpoints)
```dart
abstract class NotificationsRemoteDataSource {
  Future<NotificationPreferencesModel> getPreferences(String parentId);
  Future<NotificationPreferencesModel> updatePreferences(
    String parentId,
    NotificationPreferencesModel preferences,
  );
  Future<List<NotificationModel>> getNotifications(
    String parentId, {
    int limit = 50,
    bool unreadOnly = false,
  });
  Future<NotificationModel> markNotificationRead(
    String parentId,
    String notificationId,
  );
}
```

### TracksRemoteDataSource (from M1/M2, already exists?)
```dart
abstract class TracksRemoteDataSource {
  // Browse & assign
  Future<List<LearningTrackModel>> browseTracks({filters});
  Future<LearningTrackModel> getTrackDetail(String trackId);
  Future<TrackAssignmentModel> assignTrack(String childId, String trackId);

  // Manage assignments
  Future<List<TrackAssignmentModel>> getAssignments(String childId);
  Future<TrackAssignmentModel> getAssignmentDetail(String childId, String assignmentId);
  Future<TrackAssignmentModel> updateAssignmentStatus(
    String childId,
    String assignmentId,
    String status,
  );
}
```

---

## Screen Implementations (25+)

### Priority 1: Core Screens (Must Have)
1. ✅ **Daily Feed Screen** - Home dashboard with sessions
2. ✅ **Session Detail Screen** - AI summary, key moments
3. ✅ **Skills Overview Screen** - Radar chart, skills list
4. ✅ **Skill Detail Screen** - History, examples
5. ✅ **Tracks Progress Screen** - Active tracks, objectives
6. ✅ **Track Detail Screen** - Objective breakdown
7. ✅ **Tracks Library Screen** - Browse, filter
8. ✅ **Notifications Screen** - Notification feed
9. ✅ **Weekly Report Screen** - Wins, stats, insights
10. ✅ **Misconception Detail Screen** - Evidence, correction

### Priority 2: Important Screens (Should Have)
11. **Highlights Feed Screen** - Recent achievements
12. **Session History Screen** - Filtered list
13. **Track Assignment Flow** - Multi-step assignment
14. **Notification Preferences Screen** - Settings
15. **Settings Screen** - Parent settings
16. **Child Switcher Sheet** - Bottom sheet selector

### Priority 3: Nice to Have
17. **Child Profile Screen** - Edit child details
18. **Learning Preferences Screen** - Adjust settings
19. **Privacy Settings Screen** - Data controls
20. **Help & Support Screen** - FAQs, contact
21. **About Screen** - App info
22. **Subscription Screen** - Plan management

---

## Navigation Structure

```dart
// Bottom Navigation (Parent Shell)
BottomNavigationBar:
  - Home (Dashboard)
  - Progress (Analytics)
  - Tracks
  - Settings

// Route Structure (GoRouter)
/home
  /home/session/:sessionId
  /home/highlights

/progress
  /progress/skills/:skillId
  /progress/tracks/:assignmentId
  /progress/misconceptions/:id

/tracks
  /tracks/:trackId
  /tracks/assign

/settings
  /settings/notifications
  /settings/child-profiles
  /settings/preferences

/notifications
/reports/:week
```

---

## State Management (Riverpod Providers)

### Dashboard Providers
```dart
final dailySummaryProvider = FutureProvider.family<DailySummary, DailySummaryParams>(...);
final sessionDetailProvider = FutureProvider.family<SessionSummary, String>(...);
final highlightsProvider = FutureProvider.family<List<Highlight>, int>(...);
```

### Analytics Providers
```dart
final cognitiveSkillsProvider = FutureProvider.family<CognitiveSkillsOverview, String>(...);
final skillDetailProvider = FutureProvider.family<SkillDetail, SkillDetailParams>(...);
final trackAssignmentsProvider = FutureProvider.family<List<TrackAssignment>, String>(...);
final misconceptionsProvider = FutureProvider.family<List<Misconception>, MisconceptionParams>(...);
```

### Reports Providers
```dart
final weeklyReportProvider = FutureProvider.family<WeeklyReport, WeeklyReportParams>(...);
```

### Notifications Providers
```dart
final notificationsProvider = FutureProvider.family<List<Notification>, NotificationParams>(...);
final notificationPreferencesProvider = FutureProvider.family<NotificationPreferences, String>(...);
```

### Global Providers
```dart
final currentChildProvider = StateProvider<String?>(...);  // Selected child ID
final childrenListProvider = FutureProvider<List<ChildProfile>>(...);
```

---

## Key Widgets Library

### Chart Widgets
- `RadarChartWidget` - 15-point radar for cognitive skills
- `ProgressBarWidget` - Linear progress for objectives
- `TrendLineWidget` - Skill progression over time
- `StatsCardWidget` - Metric display card

### List Widgets
- `SessionCard` - Session summary card
- `HighlightCard` - Achievement/insight card
- `SkillCard` - Skill summary card
- `TrackCard` - Track browse card
- `ObjectiveListItem` - Objective with status
- `NotificationCard` - Notification item

### Input Widgets
- `FilterChipsRow` - Horizontal filter chips
- `SearchBarWidget` - Search input
- `DateRangePicker` - Date range selector
- `NotesInputWidget` - Parent notes input

### Layout Widgets
- `RefreshableListView` - Pull to refresh
- `EmptyStateWidget` - No data placeholder
- `ErrorWidget` - Error display
- `LoadingWidget` - Loading indicator
- `ChildSwitcher` - Header dropdown for child selection

---

## Dependencies to Add

```yaml
dependencies:
  # State Management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Navigation
  go_router: ^14.2.0

  # Charts
  fl_chart: ^0.68.0

  # UI Components
  flutter_svg: ^2.0.10
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0

  # Utilities
  intl: ^0.19.0
  timeago: ^3.6.1

dev_dependencies:
  # Code Generation
  riverpod_generator: ^2.4.0
  build_runner: ^2.4.9
  freezed: ^2.5.2
  json_serializable: ^6.8.0
```

---

## Implementation Phases

### Phase 1: Foundation (Week 1)
- [ ] Add dependencies
- [ ] Create all 28 data models
- [ ] Create all remote data sources (4 classes)
- [ ] Create repositories
- [ ] Set up Riverpod providers

**Deliverable**: API client ready, models complete

### Phase 2: Dashboard + Analytics (Week 2)
- [ ] Implement Dashboard feature (5 screens)
- [ ] Implement Analytics feature (7 screens)
- [ ] Add RadarChartWidget
- [ ] Add SkillCard, SessionCard, HighlightCard

**Deliverable**: Home and Progress tabs functional

### Phase 3: Tracks + Reports (Week 3)
- [ ] Implement Tracks feature (5 screens)
- [ ] Implement Reports feature (2 screens)
- [ ] Add TrackCard, FilterChips
- [ ] Add PDF export integration

**Deliverable**: Tracks tab functional, weekly reports available

### Phase 4: Notifications + Settings (Week 4)
- [ ] Implement Notifications feature (3 screens)
- [ ] Implement Settings screens (4 screens)
- [ ] Add bottom navigation
- [ ] Add child switcher
- [ ] Polish UI, error handling, loading states

**Deliverable**: Complete parent dashboard, all 25+ screens

---

## Testing Strategy

### Unit Tests
- Model serialization/deserialization
- Repository logic
- Use case business logic

### Widget Tests
- Individual widget rendering
- User interaction handling
- State updates

### Integration Tests
- API integration
- Navigation flows
- End-to-end user journeys

---

## Next Steps

1. **Create foundation**: Models + API client
2. **Build one complete feature**: Dashboard (to establish pattern)
3. **Replicate pattern**: Analytics, Tracks, Reports, Notifications
4. **Polish**: Navigation, error handling, loading states
5. **Test**: Unit, widget, integration tests

**Estimated Timeline**: 4 weeks full-time development

This plan provides a complete roadmap for implementing the parent dashboard in Flutter, with all user journeys covered and a clear path to completion.
