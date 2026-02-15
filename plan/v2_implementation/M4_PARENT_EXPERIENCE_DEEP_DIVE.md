# M4: Parent Experience - Deep Dive User Journeys

## Context

Parents are the paying customers and decision-makers. They need to:
1. **Understand value**: See concrete progress in their child's learning
2. **Build trust**: Feel confident the AI is teaching appropriately
3. **Stay engaged**: Get regular insights without overwhelming detail
4. **Take action**: Easily manage learning tracks and settings

The current plan is too minimal. Let's design the complete parent experience.

---

## User Personas

### Primary: Sarah (Working Parent)
- **Age**: 35, Software Engineer
- **Children**: 2 kids (7yo daughter, 9yo son)
- **Time**: 15-30 min/day for child learning oversight
- **Pain Points**:
  - Can't track what kids are actually learning
  - Doesn't know if screen time is productive
  - Wants evidence of progress for spouse/family
- **Goals**:
  - Quick daily check-in on progress
  - Confidence that learning is happening
  - Easy to show grandparents "look what they learned!"

### Secondary: Raj (Involved Dad)
- **Age**: 40, Business Owner
- **Children**: 1 child (8yo son)
- **Time**: Deeply involved, 1-2 hours/day
- **Pain Points**:
  - Wants detailed insights into learning gaps
  - Concerned about specific skill development
  - Wants to customize learning path
- **Goals**:
  - Detailed analytics and progress tracking
  - Ability to assign specific learning tracks
  - Evidence to discuss with tutors/teachers

---

## Core User Journeys

### Journey 1: Daily Check-In (Sarah)
**Goal**: Quick 2-minute overview of today's learning

**Flow**:
1. Open app → **Home Dashboard**
   - See today's session summary card
   - "Ava had 2 conversations today (18 mins)"
   - Quick stats: "3 skills practiced, 1 objective mastered"
   - Recent highlight: "🎉 Mastered equivalent fractions!"

2. Tap session card → **Session Detail**
   - See conversation summary (AI-generated)
   - Key moments: "Explained why 1/2 = 2/4"
   - Skills practiced: Causal Reasoning (↑), Pattern Recognition
   - Academic progress: Fractions track 40% → 50%

3. Return to home
   - Swipe to see yesterday's session
   - Week overview: 5 sessions, 45 mins total

**Key Screens**:
- Home Dashboard (Daily Feed)
- Session Detail View
- Quick Stats Card

---

### Journey 2: Weekly Deep Dive (Raj)
**Goal**: Understand learning patterns and progress over time

**Flow**:
1. Open app → Navigate to **Progress Tab**

2. View **Cognitive Skills Overview**
   - Radar chart showing 15 cognitive skills
   - 3 skills actively coached (highlighted)
   - Trend arrows: ↑ Causal Reasoning, → Pattern Recognition
   - Tap skill → Detailed skill view

3. Navigate to **Skill Detail: Causal Reasoning**
   - Level progression: 2/10 → 3/10 (this week)
   - Success rate: 7/10 attempts successful
   - Recent examples:
     - "Explained why plants need sunlight"
     - "Predicted what would happen if ice melted"
   - Assessment history graph (last 30 days)
   - Next milestone: "Level 4 - Transfer reasoning to new contexts"

4. Navigate to **Academic Tracks**
   - See active track: "Fractions - Class 4"
   - Progress bar: 3/6 objectives completed
   - Tap to see objective breakdown

5. View **Track Progress Detail**
   - List of 6 objectives with status:
     - ✅ What is a Fraction (Mastered 2 days ago)
     - ✅ Types of Fractions (Mastered yesterday)
     - ✅ Equivalent Fractions (Mastered today)
     - 🔄 Comparing Fractions (In Progress - 2/5 correct)
     - ⏸️ Adding Fractions (Not Started)
     - ⏸️ Subtracting Fractions (Not Started)
   - Current objective detail:
     - Attempts: 2 correct, 1 incorrect
     - Last misconception: "Thought 1/4 > 1/3 because 4 > 3"
     - Agent's teaching approach: Using visual fraction bars

6. Export progress report
   - PDF with charts and highlights
   - Share with spouse, grandparents, tutor

**Key Screens**:
- Progress Tab (Overview)
- Cognitive Skills Radar Chart
- Skill Detail View
- Academic Tracks List
- Track Progress Detail
- Objective Detail View
- Export/Share Progress Report

---

### Journey 3: Assigning Learning Track (Raj)
**Goal**: Find and assign appropriate academic track for child

**Flow**:
1. Navigate to **Tracks Library**
   - Featured tracks (curated by team)
   - Filter by:
     - Subject (Math, English, Hindi, Science, etc.)
     - Board (CBSE, ICSE, State, Universal)
     - Grade (Class 1-10)
     - Age (4-14)
   - Search bar

2. Apply filters: Math + CBSE + Class 4
   - See 8 matching tracks
   - Sort by: Recommended, Popular, Recently Added

3. Tap **"Fractions - Class 4 (CBSE)"**
   - Track detail page:
     - Description and objectives (6 total)
     - Estimated time: 4.5 hours
     - Skills practiced: Numerical Reasoning, Pattern Recognition
     - Age range: 8-10
     - Preview first objective
   - See reviews/ratings (future)
   - "Assign to Child" button

4. Tap "Assign to Child"
   - Select child (if multiple)
   - Confirm modal: "Start Fractions track for Aarav?"
   - Assign

5. Confirmation screen
   - "Track assigned! Aarav will start learning about fractions in the next conversation."
   - Quick action: "Start conversation now"
   - Navigate to track progress

**Key Screens**:
- Tracks Library (Browse)
- Track Detail View
- Child Selection (if multiple)
- Assignment Confirmation
- Quick Action Prompt

---

### Journey 4: Understanding a Misconception (Sarah)
**Goal**: See what child got wrong and how it's being addressed

**Flow**:
1. Notification: "Ava struggled with a concept today"
   - Tap notification

2. **Misconception Detail View**
   - Track: Fractions - Class 4
   - Objective: Comparing Fractions
   - What happened: "Ava thought 1/4 is bigger than 1/3"
   - Misconception: "Larger denominator = larger fraction"
   - Evidence: [Shows actual conversation snippet]
     - Agent: "Which is bigger: 1/3 or 1/4?"
     - Ava: "1/4 because 4 is bigger than 3"
   - Agent's response:
     - "Great try! Let's think about it with pizza..."
     - [Shows how agent corrected]
   - What's next:
     - "Will practice with visual fraction bars"
     - "Will revisit in next conversation"
   - Parent action: "Mark as reviewed"

3. Optional: Add note for agent
   - "Focus on using pizza examples, she loves pizza"
   - Submit note

**Key Screens**:
- Misconception Notification
- Misconception Detail View
- Conversation Snippet View
- Parent Notes Input

---

### Journey 5: Managing Multiple Children (Sarah)
**Goal**: Track progress for both kids independently

**Flow**:
1. **Home Dashboard**
   - Child switcher at top
   - Currently viewing: Ava (7yo)
   - Tap switcher

2. **Child Selection Sheet**
   - List of children with quick stats:
     - 👧 Ava (7yo) - 2 sessions today
     - 👦 Arjun (9yo) - 1 session today
   - Tap Arjun

3. Dashboard updates to show Arjun's data
   - Different tracks, skills, progress
   - All navigation stays on Arjun's context

4. Compare children (optional feature)
   - Tap "Compare" button
   - Side-by-side view:
     - Active learning time
     - Skills being developed
     - Academic tracks in progress
   - Not competitive, just informative

**Key Screens**:
- Child Switcher (Header)
- Child Selection Sheet
- Child Comparison View (optional)

---

### Journey 6: Session Continuity (Child Experience)
**Goal**: Child seamlessly continues previous conversation

**Flow**:
1. Child opens app
   - Sees character selection screen (Sparky, Luna, Dexter)

2. If last session < 24h ago with Sparky:
   - **Continue or New Prompt**:
     - "Continue with Sparky where you left off?"
     - Shows brief context: "You were learning about equivalent fractions"
     - Buttons: [Continue] [Start Fresh]

3. Child taps Continue
   - Loads session with Sparky
   - Agent: "Hey! Want to keep practicing fractions? We were just about to try comparing them!"
   - Seamless continuation

4. Or child taps Start Fresh
   - New session created
   - Agent: "Hi! What do you want to talk about today?"

**Key Screens** (Child-facing):
- Character Selection
- Continue/New Decision Prompt
- Chat Interface

**Parent Visibility**:
- Parent can see session history grouped by character
- Filter sessions: "All Sparky sessions" or "All Luna sessions"

---

### Journey 7: Pausing/Resuming Track (Sarah)
**Goal**: Temporarily pause a track, resume later

**Flow**:
1. Navigate to Active Tracks
   - See "Fractions - Class 4" (50% complete)

2. Tap track → Track actions menu
   - Options:
     - View Progress
     - Pause Track
     - Abandon Track (with confirmation)

3. Tap "Pause Track"
   - Confirmation: "Pause fractions learning?"
   - "Ava won't see fractions questions until you resume"
   - [Pause] [Cancel]

4. Tap Pause
   - Track moved to "Paused" section
   - Can resume anytime with one tap

5. Later: Resume track
   - Tap "Resume"
   - Track becomes active again
   - Agent picks up where child left off

**Key Screens**:
- Active Tracks List
- Track Actions Menu
- Pause Confirmation
- Paused Tracks Section
- Resume Action

---

### Journey 8: Weekly Progress Digest (Sarah)
**Goal**: Get weekly summary email/notification

**Flow**:
1. Monday morning: Receive email
   - Subject: "Ava's Learning Highlights - Week of Feb 12"

2. Email content:
   - **This Week's Wins** 🎉
     - Mastered Equivalent Fractions
     - Level up in Causal Reasoning (2 → 3)
   - **Activity Summary**
     - 5 conversations (47 minutes)
     - 8 cognitive skills practiced
     - 2 academic objectives completed
   - **What's Next**
     - Working on: Comparing Fractions
     - Upcoming: Adding Fractions
   - **Need Attention?**
     - Struggled with denominator comparison (see details)
   - [View Full Report in App]

3. Tap link → Opens app to weekly report

4. **Weekly Report Screen**
   - Interactive charts
   - Session timeline
   - Detailed skill breakdown
   - Academic progress
   - Export as PDF

**Key Screens/Features**:
- Weekly Email Digest
- Weekly Report In-App
- Export to PDF

---

## Additional Parent Screens

### 1. Settings & Preferences
- **Child Profile Management**
  - Name, age, interests
  - Grade level, school board
  - Learning goals (parent-defined)
  - Character preferences

- **Learning Preferences**
  - Active cognitive skills (select 3 max)
  - Academic focus areas
  - Session length preferences
  - Difficulty adjustment

- **Notifications**
  - Daily summary (on/off)
  - Weekly digest (on/off)
  - Milestone alerts (on/off)
  - Misconception alerts (on/off)

- **Privacy & Data**
  - Memory opt-in/out
  - Data retention (7/30/90 days)
  - Export data
  - Delete account

### 2. Insights & Analytics
- **Learning Patterns**
  - Best time of day for learning
  - Average session length
  - Engagement trends
  - Skill development velocity

- **Cognitive Development**
  - Radar chart with trend lines
  - Skill correlation analysis
  - Strengths and growth areas
  - Personalized recommendations

- **Academic Progress**
  - Track completion rates
  - Objective mastery timeline
  - Common misconceptions
  - Learning pace compared to estimates

### 3. Community & Support
- **Learning Library**
  - Browse all available tracks
  - Saved tracks (wishlist)
  - Completed tracks
  - Recommended tracks

- **Help & Support**
  - FAQs
  - Chat support
  - Video tutorials
  - Community forum (future)

### 4. Subscription & Billing
- **Plan Management**
  - Current plan details
  - Usage statistics
  - Upgrade/downgrade
  - Payment methods

- **Billing History**
  - Invoices
  - Payment receipts
  - Subscription renewal dates

---

## Information Architecture

```
App Structure
│
├── Home (Tab 1)
│   ├── Daily Feed
│   │   ├── Today's Sessions
│   │   ├── Highlights
│   │   └── Quick Actions
│   ├── Session Detail
│   └── Notifications Center
│
├── Progress (Tab 2)
│   ├── Overview Dashboard
│   ├── Cognitive Skills
│   │   ├── Radar Chart
│   │   ├── Skill List
│   │   └── Skill Detail
│   ├── Academic Tracks
│   │   ├── Active Tracks
│   │   ├── Track Progress Detail
│   │   ├── Objective Detail
│   │   └── Paused/Completed
│   └── Weekly Reports
│
├── Tracks (Tab 3)
│   ├── Library (Browse)
│   ├── Track Detail
│   ├── Assignment Flow
│   ├── Search & Filters
│   └── Saved Tracks
│
├── Chat (Tab 4)
│   ├── Character Selection
│   ├── Continue/New Prompt
│   └── Active Conversation
│
└── Settings (Tab 5)
    ├── Child Profiles
    ├── Learning Preferences
    ├── Notifications
    ├── Privacy & Data
    ├── Subscription
    └── Support
```

---

## Backend APIs Needed (New)

### 1. Daily Feed / Home Dashboard
```
GET /api/v1/children/{child_id}/daily-summary
Response: {
  today_sessions: [SessionSummary],
  highlights: [Highlight],
  stats: {
    session_count: 2,
    total_minutes: 18,
    skills_practiced: 3,
    objectives_mastered: 1
  }
}

GET /api/v1/children/{child_id}/session-summary/{session_id}
Response: {
  session_id,
  started_at,
  duration_minutes,
  conversation_summary: "AI-generated summary",
  key_moments: [Moment],
  skills_practiced: [SkillProgress],
  academic_progress: AcademicSnapshot
}
```

### 2. Cognitive Skills Analytics
```
GET /api/v1/children/{child_id}/cognitive-skills
Response: {
  skills: [
    {
      skill_id,
      skill_name,
      current_level: 3,
      progress: 0.7,
      trend: "up",
      active: true,
      recent_examples: [Example],
      assessment_history: [Assessment]
    }
  ],
  active_skills: ["skill_1", "skill_2", "skill_3"]
}

GET /api/v1/children/{child_id}/cognitive-skills/{skill_id}
Response: {
  skill_id,
  skill_name,
  description,
  current_level,
  level_progression: [
    { date, level, assessment }
  ],
  success_rate,
  recent_examples,
  next_milestone,
  assessment_history_graph: [DataPoint]
}
```

### 3. Session Continuity
```
GET /api/v1/children/{child_id}/latest-session?character_id={id}
Response: {
  session_id,
  character_id,
  started_at,
  last_message_at,
  can_continue: true,  // within 24h
  context_summary: "Learning about equivalent fractions",
  message_count: 8
}
```

### 4. Misconceptions
```
GET /api/v1/children/{child_id}/misconceptions?status=unreviewed
Response: {
  misconceptions: [
    {
      id,
      track_id,
      objective_id,
      detected_at,
      description: "Larger denominator = larger fraction",
      evidence: ConversationSnippet,
      agent_response: AgentCorrection,
      status: "unreviewed",
      parent_notes: null
    }
  ]
}

PATCH /api/v1/children/{child_id}/misconceptions/{id}
Request: { status: "reviewed", parent_notes: "Focus on pizza examples" }
```

### 5. Weekly Reports
```
GET /api/v1/children/{child_id}/weekly-report?week=2025-W07
Response: {
  week_start,
  week_end,
  wins: [Win],
  activity_summary: Stats,
  whats_next: [Upcoming],
  needs_attention: [Issue],
  detailed_breakdown: FullReport
}

POST /api/v1/children/{child_id}/weekly-report/{week}/export
Response: { pdf_url }
```

### 6. Insights & Analytics
```
GET /api/v1/children/{child_id}/learning-patterns
Response: {
  best_time_of_day: "afternoon",
  avg_session_length: 9.5,
  engagement_trend: "increasing",
  skill_velocity: {
    causal_reasoning: 0.5,  // levels per week
    pattern_recognition: 0.3
  }
}

GET /api/v1/children/{child_id}/recommendations
Response: {
  tracks: [RecommendedTrack],
  skills_to_focus: [Skill],
  reasoning: "Based on current interests and progress"
}
```

---

## UI/UX Principles

### 1. **Progressive Disclosure**
- Show summary first, details on demand
- Don't overwhelm with data
- Use collapsible sections

### 2. **Actionable Insights**
- Every insight should suggest an action
- "What can I do about this?"
- Clear CTAs

### 3. **Emotional Connection**
- Celebrate wins prominently
- Frame challenges positively
- Use encouraging language

### 4. **Visual Hierarchy**
- Most important info at top
- Use color/size to indicate importance
- Consistent iconography

### 5. **Responsive & Fast**
- Load summaries first, details async
- Optimistic updates
- Skeleton screens

---

## Success Metrics (M4)

### Parent Engagement
- Daily active users (DAU)
- Weekly active users (WAU)
- Session detail view rate
- Track assignment rate
- Settings/preferences update rate

### Feature Adoption
- % parents viewing cognitive skills
- % parents viewing academic progress
- % parents exporting reports
- % parents reviewing misconceptions

### Retention Indicators
- Weekly digest open rate
- Return rate after notifications
- Multi-child account usage
- Track completion correlation with retention

---

## Implementation Priority

### Phase 1: Core Views (Week 1-2)
1. Home Dashboard with daily feed
2. Session detail view
3. Progress tab with cognitive skills radar
4. Academic tracks list and detail
5. Track assignment flow

### Phase 2: Advanced Analytics (Week 3)
1. Skill detail views with history
2. Objective detail with misconceptions
3. Weekly report screen
4. Insights & patterns

### Phase 3: Engagement Features (Week 4)
1. Session continuity flow
2. Notifications system
3. Misconception review flow
4. Export/share functionality

### Phase 4: Settings & Polish (Week 5)
1. Settings screens
2. Multi-child management
3. Privacy controls
4. Help & support

---

## Open Questions

1. **Notification Strategy**: Push vs email vs in-app only?
2. **Comparison Features**: Show peer benchmarks or avoid comparison?
3. **Gamification**: Points/badges for parents or keep it serious?
4. **Social Features**: Parent community, sharing achievements?
5. **Teacher Integration**: Export reports for teachers?
6. **Multi-language**: Hindi, regional languages for parent UI?

---

This is a **much deeper** parent experience that gives them true visibility and control over their child's learning journey.
