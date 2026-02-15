# M4 Backend Implementation Plan

## Overview

Based on the deep dive into parent user journeys, M4 requires significant backend work beyond what was initially scoped. This document outlines all backend APIs, services, and data models needed to support the full parent experience.

---

## New Backend Services

### 1. Analytics Service (`analytics_service.py`)
**Purpose**: Generate insights, summaries, and analytics for parent dashboard

**Methods**:
```python
async def get_daily_summary(child_id: str, date: date) -> DailySummary
async def get_session_summary(session_id: str) -> SessionSummary
async def get_cognitive_skills_overview(child_id: str) -> CognitiveSkillsOverview
async def get_skill_detail(child_id: str, skill_id: str) -> SkillDetail
async def get_weekly_report(child_id: str, week: str) -> WeeklyReport
async def get_learning_patterns(child_id: str) -> LearningPatterns
async def generate_recommendations(child_id: str) -> Recommendations
```

### 2. Summary Generation Service (`summary_service.py`)
**Purpose**: Use Claude to generate human-readable summaries of conversations

**Methods**:
```python
async def generate_session_summary(session_id: str) -> str
async def extract_key_moments(session_id: str) -> List[KeyMoment]
async def generate_weekly_digest(child_id: str, week: str) -> WeeklyDigest
```

### 3. Misconception Service (`misconception_service.py`)
**Purpose**: Track, categorize, and surface learning misconceptions

**Methods**:
```python
async def record_misconception(child_id: str, data: MisconceptionData) -> Misconception
async def get_misconceptions(child_id: str, status: str = None) -> List[Misconception]
async def mark_reviewed(misconception_id: str, parent_notes: str = None) -> None
async def get_common_misconceptions(track_id: str) -> List[CommonMisconception]
```

### 4. Notification Service (`notification_service.py`)
**Purpose**: Manage parent notifications and weekly digests

**Methods**:
```python
async def send_daily_summary(parent_id: str) -> None
async def send_weekly_digest(parent_id: str) -> None
async def send_milestone_alert(parent_id: str, milestone: Milestone) -> None
async def send_misconception_alert(parent_id: str, misconception: Misconception) -> None
```

---

## New Data Models

### 1. Session Summary (`SessionSummary`)
```python
class SessionSummary(BaseModel):
    session_id: str
    child_id: str
    started_at: datetime
    ended_at: datetime
    duration_minutes: float
    message_count: int
    conversation_summary: str  # AI-generated
    key_moments: List[KeyMoment]
    skills_practiced: List[SkillProgress]
    academic_snapshot: Optional[AcademicSnapshot]
    energy_trend: List[int]  # Energy levels over time
    character_id: str
```

### 2. Key Moment (`KeyMoment`)
```python
class KeyMoment(BaseModel):
    timestamp: datetime
    type: str  # "insight", "achievement", "struggle", "question"
    description: str
    evidence: str  # Quote from conversation
    context: Optional[str]
```

### 3. Skill Progress (`SkillProgress`)
```python
class SkillProgress(BaseModel):
    skill_id: str
    skill_name: str
    demonstrations: int  # Times demonstrated in session
    trend: str  # "up", "stable", "down"
    examples: List[str]
```

### 4. Daily Summary (`DailySummary`)
```python
class DailySummary(BaseModel):
    date: date
    child_id: str
    sessions: List[SessionSummary]
    highlights: List[Highlight]
    stats: DailyStats
```

### 5. Daily Stats (`DailyStats`)
```python
class DailyStats(BaseModel):
    session_count: int
    total_minutes: float
    skills_practiced: int
    objectives_mastered: int
    avg_energy_level: float
```

### 6. Highlight (`Highlight`)
```python
class Highlight(BaseModel):
    type: str  # "achievement", "milestone", "insight"
    title: str
    description: str
    icon: str
    timestamp: datetime
    related_id: Optional[str]  # session_id, skill_id, objective_id
```

### 7. Cognitive Skills Overview (`CognitiveSkillsOverview`)
```python
class CognitiveSkillsOverview(BaseModel):
    child_id: str
    skills: List[CognitiveSkillSummary]
    active_skills: List[str]
    radar_chart_data: List[RadarDataPoint]
    last_updated: datetime
```

### 8. Cognitive Skill Summary (`CognitiveSkillSummary`)
```python
class CognitiveSkillSummary(BaseModel):
    skill_id: str
    skill_name: str
    description: str
    current_level: int  # 1-10
    progress: float  # 0-1
    trend: str  # "up", "stable", "down"
    is_active: bool
    attempts: int
    success_rate: float
    last_practiced: Optional[datetime]
```

### 9. Skill Detail (`SkillDetail`)
```python
class SkillDetail(BaseModel):
    skill_id: str
    skill_name: str
    description: str
    current_level: int
    level_progression: List[LevelChange]
    success_rate: float
    recent_examples: List[SkillExample]
    assessment_history: List[AssessmentSummary]
    next_milestone: str
    estimated_time_to_next: Optional[int]  # days
```

### 10. Level Change (`LevelChange`)
```python
class LevelChange(BaseModel):
    date: datetime
    from_level: int
    to_level: int
    assessment: AssessmentSummary
    trigger: str  # "consistent_mastery", "spontaneous_demonstration"
```

### 11. Skill Example (`SkillExample`)
```python
class SkillExample(BaseModel):
    session_id: str
    timestamp: datetime
    context: str
    child_response: str
    assessment_category: str
    score: float
```

### 12. Misconception (`Misconception`)
```python
class Misconception(BaseModel):
    id: str
    child_id: str
    track_id: str
    objective_id: str
    detected_at: datetime
    description: str
    evidence: ConversationSnippet
    agent_correction: AgentCorrection
    status: str  # "unreviewed", "reviewed", "resolved"
    parent_notes: Optional[str]
    resolution_date: Optional[datetime]
```

### 13. Conversation Snippet (`ConversationSnippet`)
```python
class ConversationSnippet(BaseModel):
    session_id: str
    turns: List[ConversationTurn]
    context: str
```

### 14. Agent Correction (`AgentCorrection`)
```python
class AgentCorrection(BaseModel):
    approach: str  # "visual_aids", "scaffolding", "alternative_explanation"
    explanation: str
    effectiveness: Optional[float]  # If child tried again
```

### 15. Weekly Report (`WeeklyReport`)
```python
class WeeklyReport(BaseModel):
    child_id: str
    week_start: date
    week_end: date
    wins: List[Win]
    activity_summary: WeeklyStats
    whats_next: List[UpcomingItem]
    needs_attention: List[AttentionItem]
    detailed_breakdown: DetailedBreakdown
    export_url: Optional[str]
```

### 16. Win (`Win`)
```python
class Win(BaseModel):
    type: str  # "objective_mastered", "skill_level_up", "consistent_practice"
    title: str
    description: str
    icon: str
    date: datetime
```

### 17. Weekly Stats (`WeeklyStats`)
```python
class WeeklyStats(BaseModel):
    total_sessions: int
    total_minutes: float
    skills_practiced: int
    objectives_completed: int
    avg_energy_level: float
    daily_breakdown: List[DailyStats]
```

### 18. Learning Patterns (`LearningPatterns`)
```python
class LearningPatterns(BaseModel):
    child_id: str
    best_time_of_day: str  # "morning", "afternoon", "evening"
    avg_session_length: float
    engagement_trend: str  # "increasing", "stable", "decreasing"
    skill_velocity: Dict[str, float]  # skill_id -> levels per week
    preferred_character: str
    optimal_session_frequency: int  # sessions per week
    energy_patterns: Dict[str, float]  # time_of_day -> avg_energy
```

### 19. Recommendations (`Recommendations`)
```python
class Recommendations(BaseModel):
    child_id: str
    tracks: List[RecommendedTrack]
    skills_to_focus: List[RecommendedSkill]
    reasoning: str
    confidence: float
```

### 20. Recommended Track (`RecommendedTrack`)
```python
class RecommendedTrack(BaseModel):
    track: LearningTrack
    match_score: float
    match_reasons: List[str]
    estimated_engagement: int  # 1-10
```

---

## New API Endpoints

### Home Dashboard APIs

```python
# Daily summary
GET /api/v1/children/{child_id}/daily-summary?date=2025-02-15
Response: DailySummary

# Session summary (with AI-generated description)
GET /api/v1/children/{child_id}/sessions/{session_id}/summary
Response: SessionSummary

# Recent highlights
GET /api/v1/children/{child_id}/highlights?days=7
Response: List[Highlight]
```

### Cognitive Skills APIs

```python
# Skills overview for radar chart
GET /api/v1/children/{child_id}/cognitive-skills/overview
Response: CognitiveSkillsOverview

# Detailed skill view
GET /api/v1/children/{child_id}/cognitive-skills/{skill_id}/detail
Response: SkillDetail

# Skill assessment history (for graphs)
GET /api/v1/children/{child_id}/cognitive-skills/{skill_id}/history?days=30
Response: List[AssessmentSummary]
```

### Session Continuity APIs

```python
# Get latest session for character
GET /api/v1/children/{child_id}/latest-session?character_id={id}
Response: {
  session_id: str,
  character_id: str,
  can_continue: bool,
  context_summary: str,
  last_message_at: datetime
}

# List sessions by character
GET /api/v1/children/{child_id}/sessions?character_id={id}&limit=20
Response: List[SessionSummary]
```

### Misconceptions APIs

```python
# List misconceptions
GET /api/v1/children/{child_id}/misconceptions?status=unreviewed
Response: List[Misconception]

# Get misconception detail
GET /api/v1/children/{child_id}/misconceptions/{id}
Response: Misconception

# Mark as reviewed
PATCH /api/v1/children/{child_id}/misconceptions/{id}
Request: { status: "reviewed", parent_notes: "..." }
Response: Misconception

# Get common misconceptions for track
GET /api/v1/tracks/{track_id}/common-misconceptions
Response: List[CommonMisconception]
```

### Weekly Reports APIs

```python
# Get weekly report
GET /api/v1/children/{child_id}/weekly-report?week=2025-W07
Response: WeeklyReport

# Export weekly report as PDF
POST /api/v1/children/{child_id}/weekly-report/{week}/export
Response: { pdf_url: str, expires_at: datetime }

# Get historical reports
GET /api/v1/children/{child_id}/weekly-reports?limit=12
Response: List[WeeklyReportSummary]
```

### Analytics & Insights APIs

```python
# Learning patterns
GET /api/v1/children/{child_id}/learning-patterns
Response: LearningPatterns

# Recommendations
GET /api/v1/children/{child_id}/recommendations
Response: Recommendations

# Track recommendations (based on progress/interests)
GET /api/v1/children/{child_id}/recommended-tracks?limit=5
Response: List[RecommendedTrack]
```

### Notifications APIs

```python
# Get notification preferences
GET /api/v1/parents/{parent_id}/notification-preferences
Response: NotificationPreferences

# Update preferences
PUT /api/v1/parents/{parent_id}/notification-preferences
Request: NotificationPreferences
Response: NotificationPreferences

# Get notification history
GET /api/v1/parents/{parent_id}/notifications?limit=50
Response: List[Notification]

# Mark notification as read
PATCH /api/v1/parents/{parent_id}/notifications/{id}/read
Response: Notification
```

---

## Database Schema Updates

### New Collections

#### 1. `session_summaries`
```python
{
  _id: ObjectId,
  session_id: str (indexed, unique),
  child_id: str (indexed),
  conversation_summary: str,  # AI-generated
  key_moments: [KeyMoment],
  skills_practiced: [SkillProgress],
  academic_snapshot: AcademicSnapshot,
  energy_trend: [int],
  generated_at: datetime,
  summary_version: int
}
```

#### 2. `misconceptions`
```python
{
  _id: ObjectId,
  misconception_id: str (indexed, unique),
  child_id: str (indexed),
  track_id: str (indexed),
  objective_id: str (indexed),
  detected_at: datetime (indexed),
  description: str,
  evidence: ConversationSnippet,
  agent_correction: AgentCorrection,
  status: str (indexed),  # unreviewed, reviewed, resolved
  parent_notes: str,
  reviewed_at: datetime,
  resolution_date: datetime
}
```

#### 3. `weekly_reports`
```python
{
  _id: ObjectId,
  report_id: str (indexed, unique),
  child_id: str (indexed),
  week: str (indexed),  # "2025-W07"
  week_start: date,
  week_end: date,
  wins: [Win],
  activity_summary: WeeklyStats,
  whats_next: [UpcomingItem],
  needs_attention: [AttentionItem],
  detailed_breakdown: DetailedBreakdown,
  generated_at: datetime,
  pdf_url: str,
  pdf_expires_at: datetime
}
```

#### 4. `notifications`
```python
{
  _id: ObjectId,
  notification_id: str (indexed, unique),
  parent_id: str (indexed),
  child_id: str,
  type: str,  # daily_summary, weekly_digest, milestone, misconception
  title: str,
  body: str,
  data: dict,  # Type-specific data
  sent_at: datetime (indexed),
  read_at: datetime,
  action_url: str
}
```

#### 5. `learning_patterns` (cached analytics)
```python
{
  _id: ObjectId,
  child_id: str (indexed, unique),
  best_time_of_day: str,
  avg_session_length: float,
  engagement_trend: str,
  skill_velocity: dict,
  preferred_character: str,
  optimal_session_frequency: int,
  energy_patterns: dict,
  last_computed: datetime,
  computation_version: int
}
```

### Indexes to Add

```python
# session_summaries
await db.session_summaries.create_index([("session_id", 1)], unique=True)
await db.session_summaries.create_index([("child_id", 1), ("generated_at", -1)])

# misconceptions
await db.misconceptions.create_index([("misconception_id", 1)], unique=True)
await db.misconceptions.create_index([("child_id", 1), ("status", 1)])
await db.misconceptions.create_index([("child_id", 1), ("detected_at", -1)])
await db.misconceptions.create_index([("track_id", 1), ("objective_id", 1)])

# weekly_reports
await db.weekly_reports.create_index([("report_id", 1)], unique=True)
await db.weekly_reports.create_index([("child_id", 1), ("week", -1)])

# notifications
await db.notifications.create_index([("notification_id", 1)], unique=True)
await db.notifications.create_index([("parent_id", 1), ("sent_at", -1)])
await db.notifications.create_index([("parent_id", 1), ("read_at", 1)])

# learning_patterns
await db.learning_patterns.create_index([("child_id", 1)], unique=True)
```

---

## Background Jobs / Cron Tasks

### 1. Daily Summary Generation
**Schedule**: Every day at 8 PM local time
**Task**: Generate and cache daily summaries for all active children

```python
async def generate_daily_summaries():
    children = await get_active_children_today()
    for child in children:
        summary = await analytics_service.get_daily_summary(child.child_id, date.today())
        await cache_daily_summary(summary)
```

### 2. Weekly Report Generation
**Schedule**: Every Monday at 6 AM local time
**Task**: Generate weekly reports and send digest emails

```python
async def generate_weekly_reports():
    children = await get_active_children_last_week()
    for child in children:
        report = await analytics_service.get_weekly_report(child.child_id, current_week())
        await cache_weekly_report(report)
        await notification_service.send_weekly_digest(child.parent_id)
```

### 3. Session Summary Generation
**Schedule**: 5 minutes after session ends (delayed job)
**Task**: Generate AI summary of conversation

```python
async def generate_session_summary(session_id: str):
    summary = await summary_service.generate_session_summary(session_id)
    await db.session_summaries.insert_one(summary.model_dump())
```

### 4. Learning Patterns Computation
**Schedule**: Every day at 2 AM
**Task**: Recompute learning patterns for all children

```python
async def compute_learning_patterns():
    children = await get_all_children()
    for child in children:
        patterns = await analytics_service.get_learning_patterns(child.child_id)
        await db.learning_patterns.update_one(
            {"child_id": child.child_id},
            {"$set": patterns.model_dump()},
            upsert=True
        )
```

---

## Implementation Phases

### Phase 1: Core Data Foundation (Week 1)
**Goal**: Set up data models and basic APIs

- [ ] Create new schemas (20 models)
- [ ] Add database collections and indexes
- [ ] Implement AnalyticsService basic methods
- [ ] Create session summary endpoint
- [ ] Create daily summary endpoint

**Deliverables**:
- Session summaries API working
- Daily summary API working
- Data models in place

### Phase 2: Cognitive Skills & Progress (Week 2)
**Goal**: Build cognitive skills analytics

- [ ] Implement cognitive skills overview API
- [ ] Implement skill detail API
- [ ] Build assessment history aggregation
- [ ] Create radar chart data endpoint
- [ ] Add skill trend calculations

**Deliverables**:
- Cognitive skills overview API
- Skill detail with history
- Radar chart data

### Phase 3: Session Continuity & Misconceptions (Week 3)
**Goal**: Enable session continuity and track misconceptions

- [ ] Implement session continuity logic
- [ ] Create MisconceptionService
- [ ] Build misconception tracking in academic assessment
- [ ] Create misconception APIs
- [ ] Add parent review flow

**Deliverables**:
- Session continuity working
- Misconception tracking functional
- Parent review APIs

### Phase 4: Weekly Reports & Insights (Week 4)
**Goal**: Build weekly reports and advanced analytics

- [ ] Implement SummaryService with Claude
- [ ] Build weekly report generation
- [ ] Create learning patterns analytics
- [ ] Implement recommendations engine
- [ ] Build PDF export functionality

**Deliverables**:
- Weekly reports API
- Learning patterns insights
- Recommendations working

### Phase 5: Notifications & Background Jobs (Week 5)
**Goal**: Set up notification system and automation

- [ ] Implement NotificationService
- [ ] Build notification APIs
- [ ] Set up cron jobs for summaries
- [ ] Implement email/push notification
- [ ] Add notification preferences

**Deliverables**:
- Notification system working
- Daily/weekly digests automated
- Email integration

---

## Testing Strategy

### Unit Tests
- Test each service method independently
- Mock database calls
- Test edge cases (no data, partial data)

### Integration Tests
- Test API endpoints end-to-end
- Test summary generation with real data
- Test misconception detection flow

### Performance Tests
- Load test analytics endpoints (10k children)
- Test summary generation time (<5s)
- Test weekly report generation (<30s)

---

## Open Technical Questions

1. **Caching Strategy**: Redis for hot data? TTL policies?
2. **Summary Generation**: Batch or real-time? Queue system?
3. **PDF Export**: Service like DocRaptor or self-hosted?
4. **Email Service**: SendGrid, AWS SES, or other?
5. **Push Notifications**: FCM, OneSignal, or built-in?
6. **Analytics Computation**: Pre-compute or on-demand?
7. **Time Zones**: Handle parent/child in different zones?

---

## Estimated Effort

**Backend Work**: ~5 weeks full-time
- Phase 1: 5 days
- Phase 2: 5 days
- Phase 3: 5 days
- Phase 4: 7 days
- Phase 5: 3 days

**Frontend Work** (separate): ~4 weeks full-time

**Total M4**: ~9 weeks (backend + frontend in parallel)

---

This is a comprehensive parent experience that gives real value and justifies subscription pricing.
