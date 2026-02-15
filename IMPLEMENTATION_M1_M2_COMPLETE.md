# M1 + M2 Implementation Complete

## Summary

I've successfully implemented **Milestone 1 (Data Layer + Cognitive Expansion)** and **Milestone 2 (Parent Track Management + Core Learning Loop)** of the V2 Dual-Taxonomy Learning Engine.

## What Was Implemented

### M1: Data Layer + Cognitive Expansion

#### 1. New Schemas (`backend/app/schemas/learning_track.py`)
- **LearningObjective**: Individual learning objective with order, prerequisites, assessment criteria, difficulty (1-5), hints
- **LearningTrack**: Track template with slug, title, description, subject, board, grade_level, age_range, objectives list
- **ObjectiveProgress**: Per-objective tracking (status, attempts, correct_attempts, last_attempted_at, mastered_at)
- **TrackAssignment**: Links track to child with current_objective_id and progress array
- **AcademicAssessment**: Correctness-based assessment with is_correct, partial_credit, evidence, misconception
- Request/Response models: TrackCreateRequest, TrackUpdateRequest, TrackAssignRequest, etc.

#### 2. Updated Existing Schemas
- **structured_outputs.py**:
  - Added `AcademicAttempt` class for Layer 2 assessments
  - Extended `Mode` enum with `ACADEMIC_FOCUSED`
  - Added `academic_assessment` field to `AgentResponse`
- **db_models.py**:
  - Added `active_track_ids: List[str]` to `ChildDocument`
  - Added `academic_context_snapshot: Optional[Dict]` to `SessionDocument`
- **__init__.py**: Exported all new schemas

#### 3. Database Indexes (`backend/app/db/mongo.py`)
Added indexes for new collections:
- `learning_tracks`: track_id (unique), slug (unique), (subject, is_active), age_range
- `track_assignments`: assignment_id (unique), (child_id, status), (child_id, track_id unique)
- `academic_assessments`: (child_id, track_id, objective_id), session_id

#### 4. Expanded Skill Catalog (`backend/app/skills/skill_catalog.py`)
Expanded from 5 to **15 cognitive skills**:
- **Existing**: causal_reasoning, comparison, prediction, classification, sequencing
- **New**: pattern_recognition, creative_thinking, logical_deduction, spatial_reasoning, problem_decomposition, analogical_thinking, hypothesis_formation, metacognition, perspective_taking, numerical_reasoning

### M2: Parent Track Management + Core Learning Loop

#### 5. New Services

**`backend/app/services/learning_track_service.py`**:
- `create_track()`: Admin CRUD
- `get_all_tracks()`, `get_track()`, `update_track()`, `delete_track()`
- `assign_track()`: Parent assigns track to child
- `get_assignments()`, `get_assignment()`, `update_assignment_status()`, `abandon_assignment()`
- `get_current_academic_context()`: Returns current objective context for agent prompt
- `record_academic_assessment()`: Updates ObjectiveProgress, checks mastery (3 correct or 5 total)
- `_advance_to_next_objective()`: Advances to next objective when mastered, completes assignment when done

**`backend/app/services/academic_assessment_service.py`**:
- `process_academic_assessment()`: Persists assessment, finds assignment, updates progress
- `get_recent_assessments()`: Query assessments by child/track

#### 6. Admin API Routes (`backend/app/api/routes/admin_tracks.py`)
- `POST /api/v1/admin/tracks`: Create track
- `GET /api/v1/admin/tracks`: List all tracks (include_inactive flag)
- `GET /api/v1/admin/tracks/{track_id}`: Get track detail
- `PUT /api/v1/admin/tracks/{track_id}`: Update track
- `DELETE /api/v1/admin/tracks/{track_id}`: Soft delete

#### 7. Parent API Routes (`backend/app/api/routes/tracks.py`)
- `GET /api/v1/tracks`: Browse tracks (filter by subject, board, age)
- `GET /api/v1/tracks/{track_id}`: Track detail
- `POST /api/v1/children/{child_id}/tracks`: Assign track to child
- `GET /api/v1/children/{child_id}/tracks`: List assignments with progress summary
- `GET /api/v1/children/{child_id}/tracks/{assignment_id}`: Detailed progress
- `PATCH /api/v1/children/{child_id}/tracks/{assignment_id}`: Pause/resume/abandon
- `DELETE /api/v1/children/{child_id}/tracks/{assignment_id}`: Abandon assignment

#### 8. Updated Services

**`backend/app/services/dependencies.py`**:
- Added `get_learning_track_service()` and `get_academic_assessment_service()` singleton getters

**`backend/app/services/claude_service.py`**:
- Updated `_build_system_prompt()`:
  - Layer 1 section: "COGNITIVE SKILLS (LAYER 1 — ALWAYS ON)"
  - Layer 2 section: "ACADEMIC OBJECTIVE (LAYER 2 — ACTIVE TRACK)" with track_title, objective, concept, assessment_criteria, difficulty, hints, progress
  - Layer 2 section only included when `get_current_academic_context()` returns data
- Updated structured output instruction to include optional `academic_assessment` field

**`backend/app/api/websocket.py`**:
- Added processing for `academic_assessment` in agent response
- Calls `academic_assessment_service.process_academic_assessment()` after response completes
- Both Layer 1 (cognitive) and Layer 2 (academic) assessments now processed independently

#### 9. Application Setup (`backend/app/main.py`)
- Registered new routers: `admin_tracks.router`, `tracks.router`
- Initialize `learning_track_service.db` and `academic_assessment_service.db` on startup
- Warn if no tracks found in database

#### 10. Seed Script (`backend/scripts/seed_tracks.py`)
Creates 3 starter tracks:

**Track 1: "Fractions — Class 4 (CBSE)"**
- Subject: math, Board: CBSE, Age: 8-10
- 6 objectives: What is a Fraction → Types → Equivalent → Comparing → Adding (same denom) → Subtracting

**Track 2: "Reading Comprehension (Age 7-8)"**
- Subject: english, Board: null (universal), Age: 7-8
- 5 objectives: Main Idea → Characters → Sequence → Predictions → Feelings

**Track 3: "Basic Hindi Grammar (Class 3)"**
- Subject: hindi, Board: CBSE, Age: 7-9
- 5 objectives: Sangya → Sarvanam → Visheshan → Kriya → Vachan

## Architecture

### Dual-Layer System

**Layer 1 — Cognitive Skills (Always On)**:
- 15 cognitive skills from catalog
- Qualitative rubric assessment (async)
- Skill ledger with confidence tracking
- Max 3 active skills per child
- Domain-agnostic "how to think" skills

**Layer 2 — Academic Tracks (When Assigned)**:
- Structured learning objectives
- Correctness-based assessment (immediate)
- Linear progression through objectives
- Mastery threshold: 3 correct in a row OR 5 total correct
- Subject-specific "what to learn" content

### Agent Integration

**System Prompt Structure**:
```
## YOUR PERSONA
{character persona}

## ENGINE RULES
{existing rules + structured output format}

## CHILD CONTEXT
Age: {age}, Interests: {interests}

## COGNITIVE SKILLS (LAYER 1 — ALWAYS ON)
Coach these invisibly: {active_skills}
Signal observations in `skill_attempted`.

## ACADEMIC OBJECTIVE (LAYER 2 — ACTIVE TRACK)  ← Only when track active
Track: {track_title}
Current Objective: {objective_title}
Concept: {concept}
Assessment Criteria: {assessment_criteria}
Difficulty: {difficulty}/5
Hints: {hints}
Progress: {attempts} attempts, {correct}/{needed} to master

Weave this concept into conversation naturally.
Signal correctness in `academic_assessment`.
```

**Agent Response JSON**:
```json
{
  "response_text": "Message to child",
  "skill_attempted": { ... },  // Layer 1
  "energy_level": 7,
  "should_assess": false,
  "mode": "free_conversation",
  "confidence": 0.9,
  "active_skills": ["skill_id_1"],
  "academic_assessment": {     // Layer 2 (optional)
    "track_id": "...",
    "objective_id": "...",
    "is_correct": true,
    "partial_credit": 0.0,
    "confidence": 0.85,
    "evidence": "...",
    "misconception": null
  }
}
```

### Data Flow

**Track Assignment**:
1. Parent browses tracks (filtered by subject/board/age)
2. Parent assigns track to child
3. `TrackAssignment` created with all objectives initialized to "not_started"
4. First objective set as `current_objective_id`
5. Assignment ID added to child's `active_track_ids`

**Conversation with Academic Track**:
1. WebSocket handler loads child profile
2. `learning_track_service.get_current_academic_context()` returns current objective
3. System prompt includes Layer 2 section
4. Agent responds with `academic_assessment` populated
5. `academic_assessment_service.process_academic_assessment()` persists and updates progress
6. If mastery threshold met → advance to next objective
7. If all objectives mastered → mark assignment completed

## Files Modified

### New Files (10):
1. `backend/app/schemas/learning_track.py`
2. `backend/app/services/learning_track_service.py`
3. `backend/app/services/academic_assessment_service.py`
4. `backend/app/api/routes/admin_tracks.py`
5. `backend/app/api/routes/tracks.py`
6. `backend/scripts/seed_tracks.py`

### Modified Files (8):
1. `backend/app/schemas/structured_outputs.py` - Added AcademicAttempt, Mode.ACADEMIC_FOCUSED, academic_assessment field
2. `backend/app/schemas/__init__.py` - Exported new schemas
3. `backend/app/schemas/db_models.py` - Added active_track_ids, academic_context_snapshot
4. `backend/app/db/mongo.py` - Added indexes for 3 new collections
5. `backend/app/skills/skill_catalog.py` - Expanded to 15 skills
6. `backend/app/services/dependencies.py` - Added service getters
7. `backend/app/services/claude_service.py` - Updated system prompt with Layer 2 section
8. `backend/app/api/websocket.py` - Process academic_assessment from response
9. `backend/app/main.py` - Register routers, initialize services

## Testing

### To Seed Tracks:
```bash
cd backend
source .env  # Or ensure MongoDB is running and JWT_SECRET is set
python3 scripts/seed_tracks.py
```

### To Verify M1:
```bash
# Admin can CRUD tracks
curl -H "Authorization: Bearer $ADMIN_TOKEN" \
  http://localhost:8000/api/v1/admin/tracks

# Should return 3 tracks
```

### To Verify M2:
```bash
# 1. Parent assigns track
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"track_id": "..."}' \
  http://localhost:8000/api/v1/children/$CHILD_ID/tracks

# 2. Start conversation via WebSocket
# → Agent response includes academic_assessment when child responds

# 3. Check progress
curl -H "Authorization: Bearer $TOKEN" \
  http://localhost:8000/api/v1/children/$CHILD_ID/tracks/$ASSIGNMENT_ID

# → Should show objective progress updating
```

## Next Steps (M3, M4, M5)

**M3: Cognitive Assessment Activation + Adaptive Orchestration**
- Implement `run_assessment()` using assessment subagent
- Implement module routing heuristics
- Implement skill injection gates
- Add modules collection seed data

**M4: Parent Dashboard + Session Continuity (Flutter)**
- Progress repository + datasource
- Session history with character filter
- Skill progress page (radar chart for cognitive, linear for academic)
- Track management page
- Session continuity logic

**M5: Hardening + Observability**
- Token budget refinement
- Conversation quality metrics
- SLO definitions
- Provider fallback
- Regression test suite
- Misconception tracking aggregation

## Acceptance Criteria

✅ **M1 Acceptance**:
- [x] Admin can CRUD tracks via API
- [x] 3 seed tracks created (Fractions, Reading, Hindi)
- [x] Cognitive catalog expanded to 15 skills
- [x] Database indexes created for new collections
- [x] Schemas backward compatible

✅ **M2 Acceptance**:
- [x] Parent can browse and assign tracks
- [x] Agent includes academic context in system prompt when track active
- [x] Agent returns `academic_assessment` in structured response
- [x] Objective progress updates on each assessment
- [x] Mastery detection advances to next objective
- [x] Assignment marked completed when all objectives mastered
- [x] Both Layer 1 and Layer 2 running simultaneously

## Notes

- **Token Budget**: Current system prompt ~800-1000 tokens. Academic section adds ~200-300 tokens. Total under 1500 tokens (well within limits).
- **Backward Compatibility**: All changes are additive. `academic_assessment` defaults to `None`, existing responses parse fine.
- **Performance**: Both cognitive and academic assessments run after response sent, no latency impact on user.
- **Idempotent Seeding**: Seed script can be run multiple times safely (updates existing tracks by slug).

## Dependencies Required

Ensure `.env` file has:
```
JWT_SECRET=your-secret-key-here
MONGO_ENABLED=true
MONGO_URI=mongodb://localhost:27017
MONGO_DB=idmo
```

MongoDB must be running on localhost:27017 (or adjust MONGO_URI).
