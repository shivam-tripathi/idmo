This is an important distinction and I think the current codebase has implicitly chosen one side without
  acknowledging the other exists. Let me lay out what I see.

  What "skills" mean today in the code

  The skills referenced across the SKILL.md files and the catalog design are all cognitive meta-skills —
  pattern recognition, causal reasoning, comparison, structural thinking, hypothesis testing, perspective
  taking. These are "how to think" skills. They're domain-agnostic, age-gated but not curriculum-bound, and
   they manifest in how a child reasons rather than what they know.

  This aligns with the PRD's "invisible teaching" philosophy — the child talks about dinosaurs and the
  system quietly coaches causal reasoning through the conversation. The parent sees "your child
  demonstrated causal reasoning 4 times this week with growing confidence."

  The gap you're identifying

  There's a second axis that the system doesn't model at all:

  Developmental skills (what IDMO has now):
  - Pattern recognition, perspective taking, causal reasoning
  - Transferable across any topic
  - Progress = increasing sophistication of reasoning
  - Assessment is qualitative — how the child responded
  - Parent pitch: "your child is becoming a better thinker"

  Academic learning objectives (what doesn't exist):
  - Class 4 fractions, reading comprehension, photosynthesis, Hindi grammar
  - Curriculum-bound (CBSE, ICSE, Common Core, IB — geography matters)
  - Progress = mastery of specific concepts
  - Assessment is concrete — did they get it right?
  - Parent pitch: "your child improved in math this month"

  These aren't just different content — they have different progression models, different assessment
  rubrics, different catalog structures, and critically, different purchasing psychology.

  Why this matters for the business

  A parent deciding whether to justify screen time is running two mental calculations simultaneously:

  1. "Is my child developing well?" — This is the developmental skills play. It's compelling but hard to
  prove, hard to compare, and hard to connect to school outcomes. It's a long-term sell.
  2. "Is my child keeping up in school?" — This is the academic objectives play. It's concrete, immediately
   legible ("went from 60% to 80% in fractions"), and maps to the thing parents actually worry about
  day-to-day. It's a short-term sell.

  Most ed-tech in India sells on #2 (Byju's, Vedantu, Cuemath). Almost nobody sells on #1 well — because
  it's hard to measure and harder to market. But #1 is actually IDMO's differentiator — an interest-driven
  conversation that sneaks in thinking skills is something a worksheet app can't do.

  My take: they're separate systems that share infrastructure

  I'd model them as two distinct skill taxonomies that coexist:

  Layer 1 — Cognitive Skills (what you have)
  - Fixed catalog, maybe 15-20 skills total
  - Age-gated but universal
  - Assessed through conversation quality (rubric-based, qualitative)
  - Always active in background — every conversation is an opportunity
  - This is the engine's vocabulary

  Layer 2 — Learning Objectives (what you don't have)
  - Curriculum-specific, potentially large catalog
  - Grade-bound and subject-bound
  - Assessed through correctness (did the child demonstrate understanding of this specific concept?)
  - Activated intentionally — parent or system selects a learning track
  - This is the parent's vocabulary

  The key insight: Layer 1 is the method, Layer 2 is the content. When IDMO coaches a child through a
  fractions problem (Layer 2), it does so by exercising pattern recognition and structural thinking (Layer
  1). Both get assessed, but through different lenses.

  What this means for the current plan

  The Milestone 1 skill catalog as designed is purely Layer 1. That's the right starting point — it's the
  engine's core competency and it doesn't require curriculum partnerships or localization. But the data
  model should anticipate Layer 2:

  - skill_catalog.py could have a skill_type field: "cognitive" vs "academic"
  - Academic skills would need additional fields: curriculum, grade, subject, topic
  - Assessment rubrics would differ: cognitive uses the qualitative rubric from SKILL.md, academic would
  need a correctness-based rubric
  - The parent-facing UI (Milestone 3) would present them differently — cognitive as ongoing developmental
  indicators, academic as progress-toward-mastery

  But I wouldn't build Layer 2 now. The cognitive skills are the differentiator and they work without
  curriculum dependencies. Layer 2 is a product expansion that requires curriculum content, localization,
  and likely partnerships — it's a separate product decision, not a Milestone 1-4 engineering decision.

  Want me to update the skill catalog design in Milestone 1 to leave room for this distinction, or do you
  want to think through the Layer 2 shape more before it touches the plan?


# Plan for Milestone 2: Adaptive Orchestration

Context

 The learning engine currently models only cognitive skills (pattern_recognition, causal_reasoning, etc.)
 — "how to think" skills that are domain-agnostic and assessed qualitatively. But parents need to see
 academic progress too — "my child improved in fractions" not just "my child used causal reasoning." These
  are fundamentally different: different catalogs, different assessment, different progression, different
 purchasing psychology.

 This plan overhauls v2 to support two coexisting skill taxonomies:

 - Layer 1 — Cognitive Skills: Fixed catalog (~15 skills), seeded by us, always-on background coaching,
 qualitative rubric assessment. Unchanged from current design, just expanded and activated.
 - Layer 2 — Academic Learning Tracks: Structured sequences of learning objectives, created by us (curated
  templates) and assigned by parents per child. Correctness-based assessment. Linear progress tracking
 through objectives.

 Both layers run simultaneously in conversation. A fractions discussion coaches causal_reasoning (L1)
 while teaching equivalent fractions (L2). Both assessed independently per turn.

 Decisions made:
 - We curate detailed track templates; parents browse and assign. Future: parent uploads (PDF → agent
 breakdown), but not now.
 - Tracks are structured with ordered objectives, assessment criteria, and difficulty levels.
 - Agent handles both layers simultaneously — cognitive always-on, academic when a track is active.

 ---
 New Data Model

 New Collections

 learning_tracks — Track template definitions (admin-managed content)

 track_id: str (UUID)
 slug: str (unique, e.g. "class-4-math-fractions-cbse")
 title: str
 description: str
 subject: str ("math", "english", "hindi", "science", ...)
 board: str | null ("CBSE", "ICSE", "State", null for universal)
 grade_level: str | null ("Class 4", "Age 7-8")
 age_range: [min, max]
 objectives: [LearningObjective]    # ordered list
 total_objectives: int              # denormalized
 estimated_hours: float
 tags: [str]
 is_active: bool
 created_by: str ("system" or parent_id for future)
 created_at, updated_at, deleted_at: datetime

 LearningObjective (embedded in track):
 objective_id: str (e.g. "frac-equiv-01")
 title: str ("Equivalent Fractions")
 concept: str ("Understanding that 1/2 = 2/4 = 3/6")
 order: int (1-based position in sequence)
 prerequisites: [objective_id]
 assessment_criteria: str ("Child correctly identifies 2+ equivalent fractions")
 difficulty: int (1-5)
 estimated_turns: int (default 10)
 hints: [str] (max 3, for agent prompt)
 tags: [str]

 track_assignments — Links track to child with per-objective progress

 assignment_id: str (UUID)
 child_id: str
 track_id: str
 assigned_by: str (parent_id)
 status: "active" | "paused" | "completed" | "abandoned"
 current_objective_id: str | null
 objective_progress: [ObjectiveProgress]
 started_at, paused_at, completed_at, updated_at: datetime

 ObjectiveProgress (embedded in assignment):
 objective_id: str
 status: "not_started" | "in_progress" | "practiced" | "mastered"
 attempts: int
 correct_attempts: int
 last_attempted_at: datetime | null
 mastered_at: datetime | null
 notes: [str]   # agent observations

 academic_assessments — Correctness-based assessments (distinct from cognitive)

 id: str
 child_id, session_id, message_id: str
 track_id, objective_id: str
 is_correct: bool
 partial_credit: float (0.0-1.0)
 confidence: float (0.0-1.0)
 evidence: str
 reasoning: str
 misconception_detected: str | null
 created_at: datetime

 Indexes

 # learning_tracks
 await db.learning_tracks.create_index([("track_id", 1)], unique=True)
 await db.learning_tracks.create_index([("slug", 1)], unique=True)
 await db.learning_tracks.create_index([("subject", 1), ("is_active", 1)])
 await db.learning_tracks.create_index([("age_range", 1)])

 # track_assignments
 await db.track_assignments.create_index([("assignment_id", 1)], unique=True)
 await db.track_assignments.create_index([("child_id", 1), ("status", 1)])
 await db.track_assignments.create_index([("child_id", 1), ("track_id", 1)], unique=True)

 # academic_assessments
 await db.academic_assessments.create_index([("child_id", 1), ("track_id", 1), ("objective_id", 1)])
 await db.academic_assessments.create_index([("session_id", 1)])

 Changes to Existing Models

 ChildDocument — add: active_track_ids: List[str] = [] (assignment IDs)

 SessionDocument — add: academic_context_snapshot: Optional[Dict] = None (track_id, objective_id,
 objective_title at session start)

 ---
 Schema Changes

 New in structured_outputs.py

 class AcademicAttempt(BaseModel):
     track_id: str
     objective_id: str
     is_correct: bool
     partial_credit: float = 0.0        # 0.0-1.0
     confidence: float                   # 0.0-1.0
     evidence: str
     misconception: Optional[str] = None

 Modified

 AgentResponse — add field:
 academic_assessment: Optional[AcademicAttempt] = None

 Mode enum — add:
 ACADEMIC_FOCUSED = "academic_focused"

 Backward compatible: academic_assessment defaults to None, existing responses parse fine.

 ---
 API Design

 Admin Track CRUD — app/api/routes/admin_tracks.py

 Follows character admin pattern (Depends(require_admin) for writes).

 ┌─────────────────────────────────┬────────┬───────┬──────────────────────────────────┐
 │              Route              │ Method │ Auth  │             Purpose              │
 ├─────────────────────────────────┼────────┼───────┼──────────────────────────────────┤
 │ /api/v1/admin/tracks            │ POST   │ admin │ Create track                     │
 ├─────────────────────────────────┼────────┼───────┼──────────────────────────────────┤
 │ /api/v1/admin/tracks            │ GET    │ admin │ List all tracks (incl. inactive) │
 ├─────────────────────────────────┼────────┼───────┼──────────────────────────────────┤
 │ /api/v1/admin/tracks/{track_id} │ GET    │ admin │ Track detail                     │
 ├─────────────────────────────────┼────────┼───────┼──────────────────────────────────┤
 │ /api/v1/admin/tracks/{track_id} │ PUT    │ admin │ Update track                     │
 ├─────────────────────────────────┼────────┼───────┼──────────────────────────────────┤
 │ /api/v1/admin/tracks/{track_id} │ DELETE │ admin │ Soft-delete                      │
 └─────────────────────────────────┴────────┴───────┴──────────────────────────────────┘

 Parent Track Management — app/api/routes/tracks.py

 All routes use Depends(get_current_parent) + verify_child_ownership.

 Route: /api/v1/tracks
 Method: GET
 Auth: parent
 Purpose: Browse active tracks (filterable: subject, age, board)
 ────────────────────────────────────────
 Route: /api/v1/tracks/{track_id}
 Method: GET
 Auth: parent
 Purpose: Track detail with objectives
 ────────────────────────────────────────
 Route: /api/v1/children/{child_id}/tracks
 Method: POST
 Auth: parent+owner
 Purpose: Assign track to child
 ────────────────────────────────────────
 Route: /api/v1/children/{child_id}/tracks
 Method: GET
 Auth: parent+owner
 Purpose: List child's track assignments with progress
 ────────────────────────────────────────
 Route: /api/v1/children/{child_id}/tracks/{assignment_id}
 Method: GET
 Auth: parent+owner
 Purpose: Detailed progress per objective
 ────────────────────────────────────────
 Route: /api/v1/children/{child_id}/tracks/{assignment_id}
 Method: PATCH
 Auth: parent+owner
 Purpose: Pause/resume ({"status": "paused"})
 ────────────────────────────────────────
 Route: /api/v1/children/{child_id}/tracks/{assignment_id}
 Method: DELETE
 Auth: parent+owner
 Purpose: Abandon track

 ---
 Agent Integration

 System Prompt Structure (updated _build_system_prompt)

 ## YOUR PERSONA
 {character persona}

 ## ENGINE RULES
 {existing rules + new academic rules}

 ## CHILD CONTEXT
 Age: {age}, Interests: {interests}

 ## COGNITIVE SKILLS (LAYER 1 — ALWAYS ON)
 Coach these invisibly: {active_skills list}
 Signal observations in `skill_attempted`.

 ## ACADEMIC OBJECTIVE (LAYER 2 — ACTIVE TRACK)
 Track: {track_title}
 Current Objective: {objective_title}
 Concept: {concept}
 Assessment Criteria: {assessment_criteria}
 Difficulty: {difficulty}/5
 Hints: {hints}
 Progress: {attempts} attempts, {correct}/{needed} to master

 Weave this concept into conversation naturally.
 Signal correctness in `academic_assessment`.

 ## STRUCTURED OUTPUT
 {JSON schema with both skill_attempted and academic_assessment}

 Layer 2 section omitted entirely when no active tracks — saves ~200 tokens.

 Assessment Flow (Both Layers)

 Per turn, independently:

 Cognitive (L1): should_assess=true + skill_attempted → run_assessment() (rubric-based) → gated ledger
 update. Unchanged from current design.

 Academic (L2): academic_assessment non-null → validate → persist to academic_assessments → update
 ObjectiveProgress:
 - Increment attempts, conditionally increment correct_attempts
 - If mastery threshold met (3 correct in a row OR 5 total correct): set status to mastered, advance
 current_objective_id to next objective
 - If all objectives mastered: set assignment status to completed
 - If child struggles (3+ incorrect on same objective): agent adjusts hints/approach (prompt-level, not
 code)

 Token Budget

 Current prompt: ~800-1000 tokens. Academic section adds ~200-300 tokens (only current objective, not full
  track). Total stays under 1500, well within model limits. Milestone 1 includes a basic token budget
 check to enforce this.

 ---
 New Services

 app/services/learning_track_service.py

 Follows CharacterService singleton pattern. Methods:

 # CRUD (admin)
 async def create_track(data: dict) -> LearningTrack
 async def get_all_tracks(filters=None) -> List[LearningTrack]
 async def get_track(track_id: str) -> Optional[LearningTrack]
 async def update_track(track_id: str, data: dict) -> Optional[LearningTrack]
 async def delete_track(track_id: str) -> bool  # soft delete

 # Assignment (parent)
 async def assign_track(child_id, track_id, parent_id) -> TrackAssignment
 async def get_assignments(child_id, status=None) -> List[TrackAssignment]
 async def get_assignment(assignment_id) -> Optional[TrackAssignment]
 async def update_assignment_status(assignment_id, status) -> TrackAssignment
 async def abandon_assignment(assignment_id) -> bool

 # Agent-facing
 async def get_current_academic_context(child_id) -> Optional[Dict]
     # Returns: {track_title, objective_id, objective_title, concept,
     #           assessment_criteria, difficulty, hints, attempts, correct_attempts}
     # Or None if no active tracks

 # Progress
 async def record_academic_assessment(assessment_data) -> None
 async def advance_objective(assignment_id, objective_id) -> None

 app/services/academic_assessment_service.py

 Processes academic signals from agent response:

 async def process_academic_assessment(
     child_id, session_id, message_id, academic_attempt: AcademicAttempt
 ) -> None:
     # 1. Persist to academic_assessments collection
     # 2. Update ObjectiveProgress on the assignment
     # 3. Check mastery threshold
     # 4. If mastered, advance current_objective_id
     # 5. If track completed, update assignment status

 ---
 Milestone Restructure

 M1: Data Layer + Cognitive Expansion (files: 8 new, 5 modified)

 New files:
 - app/schemas/learning_track.py — all track/objective/assignment/progress schemas
 - app/services/learning_track_service.py — CRUD + assignment + agent context
 - app/api/routes/admin_tracks.py — admin track CRUD
 - scripts/seed_tracks.py — seed 3 starter tracks

 Modified files:
 - app/schemas/db_models.py — add active_track_ids to ChildDocument, academic_context_snapshot to
 SessionDocument
 - app/schemas/__init__.py — export new schemas
 - app/db/mongo.py — add indexes for learning_tracks, track_assignments, academic_assessments
 - app/skills/skill_catalog.py — expand from 5 to 15 cognitive skills
 - app/main.py — register admin_tracks router, init LearningTrackService

 Acceptance: Admin can CRUD tracks. Seed tracks exist. Cognitive catalog expanded. Indexes created.

 M2: Parent Track Management + Core Learning Loop

 New files:
 - app/api/routes/tracks.py — parent browse/assign/progress APIs
 - app/services/academic_assessment_service.py — process academic signals

 Modified files:
 - app/schemas/structured_outputs.py — add AcademicAttempt, extend AgentResponse, extend Mode
 - app/services/claude_service.py — update _build_system_prompt with L2 section, update structured output
 instructions
 - app/services/persistence_service.py — add academic assessment persistence methods
 - app/api/websocket.py — process academic_assessment from agent response
 - app/api/routes/voice.py — same
 - app/prompts/CLAUDE.md — add L2 instructions
 - app/skills/orchestrator/SKILL.md — add dual-layer decision framework

 Acceptance: Parent can assign tracks. Agent includes academic context in prompt. Agent returns
 academic_assessment. Objective progress updates. Mastery detection works.

 M3: Cognitive Assessment Activation + Adaptive Orchestration

 New files:
 - app/services/module_router_service.py — heuristic module routing
 - app/services/skill_injector_service.py — deterministic injection gates
 - app/skills/academic_assessment/SKILL.md — academic evaluation prompt

 Modified files:
 - app/services/claude_service.py — implement run_assessment(), route_to_module(), inject_skill() stubs
 - app/db/mongo.py — add modules collection + indexes
 - scripts/seed_demo_data.py — add module seed data
 - app/skills/assessment/SKILL.md — clarify L1-only scope

 Acceptance: Cognitive assessment runs async with rubric. Module routing activates on low energy. Skill
 injection obeys spacing gates. Both L1 and L2 running simultaneously.

 M4: Parent Dashboard + Session Continuity (Flutter)

 Flutter work:
 - Progress repository + datasource
 - Session history page (with character filter)
 - Skill progress page — cognitive as radar chart, academic as linear progress bars
 - Track management page — browse, assign, view progress per objective
 - Session continuity — continue/new decision on chat entry

 Backend support:
 - GET /child/{child_id}/skill-summary — aggregated cognitive skills
 - GET /child/{child_id}/latest-session — continuity support (24h max age, character match)
 - character_id filter on session listing

 Acceptance: Parent sees both cognitive and academic progress. Can manage tracks. Child can continue
 sessions.

 M5: Hardening + Observability

 - Token budget refinement with compression (summarize history every 5 turns)
 - Conversation quality metrics (injection rate, acceptance rate, energy trend, assessment confidence)
 - SLO definitions (p95 latency < 3s, assessment fallback < 10%, parse failure < 5%)
 - Provider fallback (circuit breaker, graceful degradation)
 - Regression tests (7 scenarios: normal flow, safety block, parse fallback, memory opt-out, module
 routing, token overflow, provider fallback)
 - Academic-specific: misconception tracking aggregation, objective difficulty calibration

 Acceptance: SLOs defined and logged. All regression tests pass. Token budget enforced.

 Dependency Graph

 M1 (Data Layer)
  ├── M2 (Parent APIs + Agent Integration)
  │    └── M3 (Cognitive Activation + Orchestration)
  │         └── M4 (Flutter Dashboard)
  │              └── M5 (Hardening)
  └── (M2 and M3 can partially overlap)

 ---
 Seed Data — Starter Tracks

 Track 1: "Fractions — Class 4 (CBSE)"
 - subject: math, board: CBSE, grade: Class 4, age: [8, 10]
 - 6 objectives: What is a Fraction → Types → Equivalent → Comparing → Adding (same denom) → Subtracting
 (same denom)

 Track 2: "Reading Comprehension (Age 7-8)"
 - subject: english, board: null, age: [7, 8]
 - 5 objectives: Main Idea → Characters → Sequence → Predictions → Feelings

 Track 3: "Basic Hindi Grammar (Class 3)"
 - subject: hindi, board: CBSE, grade: Class 3, age: [7, 9]
 - 5 objectives: Sangya → Sarvanam → Visheshan → Kriya → Vachan

 ---
 Files Summary

 New (10 files)

 ┌─────────────────────────────────────────────┬────────────────────────────────────────────────┐
 │                    File                     │                    Purpose                     │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/schemas/learning_track.py               │ Track, objective, assignment, progress schemas │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/services/learning_track_service.py      │ Track CRUD, assignments, agent context         │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/services/academic_assessment_service.py │ Process academic signals, advance objectives   │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/services/module_router_service.py       │ Heuristic module routing (M3)                  │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/services/skill_injector_service.py      │ Deterministic injection gates (M3)             │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/api/routes/admin_tracks.py              │ Admin track CRUD                               │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/api/routes/tracks.py                    │ Parent track management                        │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ app/skills/academic_assessment/SKILL.md     │ Academic evaluation prompt                     │
 ├─────────────────────────────────────────────┼────────────────────────────────────────────────┤
 │ scripts/seed_tracks.py                      │ Seed starter tracks                            │
 └─────────────────────────────────────────────┴────────────────────────────────────────────────┘

 Modified (13 files)

 File: app/schemas/structured_outputs.py
 Change: +AcademicAttempt, +academic_assessment on AgentResponse, +ACADEMIC_FOCUSED mode
 ────────────────────────────────────────
 File: app/schemas/db_models.py
 Change: +active_track_ids on ChildDocument, +academic_context_snapshot on SessionDocument
 ────────────────────────────────────────
 File: app/schemas/__init__.py
 Change: Export new schemas
 ────────────────────────────────────────
 File: app/db/mongo.py
 Change: +indexes for 3 new collections (+modules in M3)
 ────────────────────────────────────────
 File: app/skills/skill_catalog.py
 Change: Expand to 15 cognitive skills
 ────────────────────────────────────────
 File: app/skills/prompt_templates.py
 Change: Templates for new skills
 ────────────────────────────────────────
 File: app/services/claude_service.py
 Change: L2 in system prompt, implement stubs (M3)
 ────────────────────────────────────────
 File: app/services/persistence_service.py
 Change: +academic assessment persistence
 ────────────────────────────────────────
 File: app/api/websocket.py
 Change: Process academic_assessment from response
 ────────────────────────────────────────
 File: app/api/routes/voice.py
 Change: Same
 ────────────────────────────────────────
 File: app/main.py
 Change: Register new routers, init services
 ────────────────────────────────────────
 File: app/prompts/CLAUDE.md
 Change: L2 instructions
 ────────────────────────────────────────
 File: app/skills/orchestrator/SKILL.md
 Change: Dual-layer decision framework

 ---
 Verification

 After each milestone:

 # M1: Data layer
 make seed-tracks
 curl -s http://localhost:8000/api/v1/admin/tracks -H "Authorization: Bearer $ADMIN_TOKEN" | jq .
 # → 3 tracks with objectives

 # M2: Parent flow + agent integration
 curl -s -X POST http://localhost:8000/api/v1/children/$CHILD_ID/tracks \
   -H "Authorization: Bearer $TOKEN" \
   -d '{"track_id": "..."}' | jq .
 # → assignment created
 # Send message via WebSocket → response includes academic_assessment when relevant
 # Check: GET /children/$CHILD_ID/tracks/$ASSIGNMENT_ID → objective progress updating

 # M3: Both layers running
 # Send conversation messages → check:
 # 1. skill_attempted populated (L1 cognitive)
 # 2. academic_assessment populated (L2 academic)
 # 3. Assessment runs async without latency impact
 # 4. Module routing kicks in on low energy

 # M4: Flutter
 # Visual verification: progress pages, track management, session continuity

 # M5: Hardening
 # Run regression test suite (7 scenarios)
 # Check SLO metrics in logs


# ADDITIONAL FINDINGS (2026-02-15 code validation)
⏺ Excellent! Now I've created a comprehensive M4 plan. Let me summarize what we've uncovered:

  M4: Much Deeper Than Initially Scoped

  What We Initially Thought M4 Was:

  - Session history page
  - Basic skill progress (radar chart)
  - Track management
  - Session continuity

  Estimated: ~1-2 weeks

  What M4 Actually Needs To Be:

  8 Major User Journeys:
  1. Daily Check-In (2 min quick view)
  2. Weekly Deep Dive (detailed analytics)
  3. Assigning Learning Tracks
  4. Understanding Misconceptions
  5. Managing Multiple Children
  6. Session Continuity (child-facing)
  7. Pausing/Resuming Tracks
  8. Weekly Progress Digests

  15+ New Screens/Views:
  - Home Dashboard (Daily Feed)
  - Session Detail with AI summaries
  - Cognitive Skills Radar Chart
  - Individual Skill Detail pages
  - Academic Track Progress with objectives
  - Misconception Review Interface
  - Weekly Report Screen
  - Learning Patterns & Insights
  - Track Library (Browse/Search/Filter)
  - Settings & Preferences
  - Notification Center
  - Export/Share functionality

  New Backend Work:
  - 4 new services: Analytics, Summary Generation, Misconception, Notification
  - 20 new data models
  - 30+ new API endpoints
  - 5 new database collections with indexes
  - 4 background jobs (daily summaries, weekly reports, session summaries, pattern computation)
  - Email/Push notification integration

  Actual Estimated Effort: ~9 weeks (5 weeks backend + 4 weeks frontend in parallel)

  Key Insights:

  1. Parents Need Visibility: They're paying customers who need to see concrete value
  2. Trust Through Transparency: Showing misconceptions and how they're addressed builds trust
  3. Actionable Insights: Not just data dumps - every insight should suggest an action
  4. Multiple Personas: Sarah (quick check-in) vs Raj (deep analysis) need different views
  5. Emotional Connection: Celebrate wins, frame challenges positively

  Most Important Features (MVP):

  If we had to prioritize for faster delivery:

  Must Have (Weeks 1-3):
  - Daily summary/feed
  - Session detail with key moments
  - Cognitive skills overview (radar chart)
  - Track assignment and progress
  - Session continuity

  Should Have (Weeks 4-5):
  - Skill detail with history
  - Misconception tracking
  - Weekly reports
  - Basic notifications

  Nice to Have (Post-launch):
  - Advanced analytics/patterns
  - PDF exports
  - Recommendation engine
  - Email digests

  Would you like me to start implementing Phase 1 of the backend work, or would you prefer to review and
  adjust the scope first?