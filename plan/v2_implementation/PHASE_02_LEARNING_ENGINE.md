# Phase 2: Learning Engine — From Chatbot to Adaptive Tutor

**Status:** Not Started
**Depends on:** Phase 1 (Auth) — Complete
**Goal:** Make the child actually learn something.

---

## Why This Phase

After Phase 1 the product has: authenticated parents, owned children, character personas, voice/text conversation, PII safety, and persistent sessions. What it doesn't have is the thing the PRD calls "the Trojan Horse" — the invisible mapping from a child's interest spark to a developmental skill, assessed without the child noticing.

Right now `claude_service.py` generates responses with `skill_attempted` and `should_assess` in its structured output, but nothing reads those signals. The assessment pipeline is a stub. The module router is a TODO. The skill injector doesn't exist. The system is a chatbot wearing a costume; this phase gives it a brain.

**The business case:** Without the learning loop, this is indistinguishable from ChatGPT-with-a-character-skin. The learning engine is the moat — it's what lets a parent justify screen time and what makes engagement compound over sessions rather than decay.

---

## Deliverables (Ordered by Impact)

### D1. Skill Template Library
### D2. Assessment Pipeline (Async)
### D3. Module Router
### D4. Skill Injector
### D5. Orchestration Integration
### D6. Parent Visibility (Flutter)
### D7. Session Continuity (Flutter)

---

## D1. Skill Template Library

**What:** A structured catalog of microskills the system can coach, with prompt templates at multiple difficulty levels.

**Why first:** Everything downstream (injection, assessment, modules) references skill IDs and prompt types. This is the vocabulary the engine thinks in.

### Files to Create

```
backend/app/skills/
  skill_catalog.py          — SkillDefinition model + SKILL_CATALOG dict
  prompt_templates.py       — Templates per skill, per difficulty, per prompt type
```

### skill_catalog.py

```python
SKILL_CATALOG = {
    "causal_reasoning": {
        "name": "Causal Reasoning",
        "description": "Understanding cause and effect relationships",
        "age_range": [6, 10],
        "prompt_types": ["prediction", "explanation", "causal"],
        "difficulty_levels": 3,
    },
    "comparison": {
        "name": "Comparison",
        "description": "Finding similarities and differences",
        "age_range": [6, 10],
        "prompt_types": ["comparison"],
        "difficulty_levels": 3,
    },
    "prediction": {
        "name": "Prediction",
        "description": "Anticipating outcomes from evidence",
        "age_range": [6, 10],
        "prompt_types": ["prediction", "sequence"],
        "difficulty_levels": 3,
    },
    "classification": {
        "name": "Classification",
        "description": "Grouping things by shared properties",
        "age_range": [6, 9],
        "prompt_types": ["comparison", "explanation"],
        "difficulty_levels": 2,
    },
    "sequencing": {
        "name": "Sequencing",
        "description": "Ordering events or steps logically",
        "age_range": [6, 8],
        "prompt_types": ["sequence"],
        "difficulty_levels": 2,
    },
}
```

### prompt_templates.py

Per-skill, per-difficulty prompt templates the Skill Injector selects from:

```python
PROMPT_TEMPLATES = {
    "causal_reasoning": {
        1: [  # Recognition
            "What do you think happens when {scenario}?",
            "Does {event_a} make {event_b} happen, or is it the other way around?",
        ],
        2: [  # Production
            "Why do you think {phenomenon} happens?",
            "If {condition} was different, what would change?",
        ],
        3: [  # Transfer
            "That reminds me of {new_topic} — do you think the same thing happens there?",
            "Can you think of something ELSE where {principle} works the same way?",
        ],
    },
    # ... other skills
}
```

**Scope:** 5 skills, 2-3 difficulty levels each, 2-4 templates per level. ~30-40 templates total. Enough to prove the loop without over-investing in content.

---

## D2. Assessment Pipeline (Async)

**What:** After a skill-injected turn, evaluate the child's response, score it, and update the skill ledger — without blocking the conversation.

**Why:** This is the "invisible testing" from PRD section 04. Without it the skill ledger never updates, so the system can't adapt difficulty or report progress.

### How It Works

```
Child responds to skill prompt
        |
        v
claude_service returns should_assess=True, skill_attempted={...}
        |
        v
persistence_service.create_assessment() — already called (stub data)
        |
        v  (NEW: async task, never blocks response)
assessment_service.evaluate()
    1. Load skill prompt that was used
    2. Load child's response
    3. Call Claude with assessment SKILL.md
    4. Get { label, score, confidence, evidence }
    5. If confidence > 0.7: update skill ledger
    6. Store assessment result in DB
```

### Files to Create

```
backend/app/skills/assessment/SKILL.md    — Assessment agent prompt (from Phase 5 plan)
backend/app/services/assessment_service.py — AssessmentService class
```

### assessment_service.py

```python
class AssessmentService:
    async def evaluate(
        self,
        child_id: str,
        session_id: str,
        message_id: str,
        skill_id: str,
        skill_prompt: str,
        child_response: str,
    ) -> AssessmentResult:
        """Call Claude to assess the child's response. Update ledger if confident."""

    async def _call_assessment_agent(
        self, skill_id: str, skill_prompt: str, child_response: str,
    ) -> dict:
        """Claude call with assessment SKILL.md, returns structured result."""

    async def _update_ledger_if_confident(
        self, child_id: str, skill_id: str, result: dict,
    ) -> None:
        """Write to skill ledger only when confidence > threshold."""
```

### Integration Points

- **WebSocket handler** (`websocket.py` lines 293-311): Already creates assessment docs. Add `asyncio.create_task(assessment_service.evaluate(...))` after response is sent.
- **Voice endpoint** (`voice.py` lines 93-105): Same — fire-and-forget after response.
- **Conversation endpoint** (`conversation.py`): Same pattern for non-streaming.

### Assessment Result Schema

Add to `schemas/db_models.py` or `schemas/auth_models.py`:

```python
class AssessmentResult(BaseModel):
    label: str           # "refusal" | "scaffolded" | "independent" | "spontaneous" | "uncertain"
    score: int           # 0-3
    confidence: float    # 0.0-1.0
    evidence: str        # Snippet from child's response
    should_update: bool  # confidence > 0.7
```

---

## D3. Module Router

**What:** When the child's interest spark is too thin to sustain 6+ turns, softly divert into a prepared conversation module that preserves the vibe.

**Why:** Most child inputs are one-shot ("cool fact", single question). Without module routing, conversations die after 2-3 turns. Modules sustain engagement long enough for skill work.

### Files to Create

```
backend/app/skills/module_router/SKILL.md       — Router agent prompt
backend/app/services/module_router_service.py    — ModuleRouterService
backend/app/skills/modules/                      — Module definitions
  alien_lab.json
  mystery_box.json
  build_a_creature.json
  two_choice_adventure.json
  silly_courtroom.json
```

### Module Document Shape (MongoDB `modules` collection)

```json
{
    "module_id": "mystery_box_01",
    "name": "Mystery Box",
    "type": "mystery",
    "description": "A series of clues leading to a surprise reveal",
    "entry_text": "Hmm, I just found a mysterious box with weird symbols on it...",
    "interest_tags": ["mysteries", "puzzles", "adventure"],
    "skill_hooks": ["causal_reasoning", "prediction", "sequencing"],
    "age_band": [6, 10],
    "estimated_turns": 8,
    "branches": [
        {"trigger": "opens box", "next": "Inside is a glowing map..."},
        {"trigger": "shakes box", "next": "Something rattles inside..."}
    ]
}
```

### ModuleRouterService

```python
class ModuleRouterService:
    async def should_route(
        self, session_history: list, child_context: dict,
    ) -> bool:
        """Heuristic check: thin initiator, engagement dropping, dead-end topic."""

    async def select_module(
        self, child_interests: list, active_skills: list, module_affinities: dict,
    ) -> dict:
        """Pick best module: interest overlap + skill compatibility + novelty."""

    def generate_bridge(
        self, child_message: str, module: dict,
    ) -> str:
        """Smooth transition: reflect initiator + offer choice + enter module."""
```

### Routing Heuristics (No LLM Call Needed)

```python
def _is_thin_initiator(history: list) -> bool:
    user_turns = [m for m in history if m["role"] == "user"]
    if len(user_turns) <= 2:
        avg_words = sum(len(m["content"].split()) for m in user_turns) / max(len(user_turns), 1)
        return avg_words < 5
    return False

def _is_engagement_dropping(history: list) -> bool:
    recent = [m for m in history[-6:] if m["role"] == "user"]
    short = sum(1 for m in recent if len(m["content"].split()) < 3)
    return short >= 3
```

### DB & Index

```python
# In mongo.py ensure_indexes
await db.modules.create_index([("module_id", 1)], unique=True)
await db.modules.create_index([("interest_tags", 1)])
await db.modules.create_index([("skill_hooks", 1)])
```

### Seed Script

Add `seed_modules()` to `seed_demo_data.py` with 5 starter modules. Add `--only modules` option.

---

## D4. Skill Injector

**What:** Select the right microskill prompt for the current conversation context — right skill, right difficulty, right prompt type, right moment.

**Why:** This is the "invisible coaching" that distinguishes the product. Without it, skill prompts are random or nonexistent.

### Files to Create

```
backend/app/skills/skill_injector/SKILL.md         — Injector agent prompt
backend/app/services/skill_injector_service.py      — SkillInjectorService
```

### SkillInjectorService

```python
class SkillInjectorService:
    async def should_inject(self, session_history: list, child_context: dict) -> bool:
        """Gate: engagement good, enough turns since last injection, no fatigue."""

    async def select_prompt(
        self,
        active_skills: list,
        current_topic: str,
        recent_attempts: list,
        child_age: int,
    ) -> dict | None:
        """Pick skill + difficulty + template. Returns None if no good fit."""

    def _fatigue_check(self, recent_attempts: list) -> bool:
        """3+ short replies or explicit refusal = fatigued."""

    def _novelty_check(self, recent_attempts: list, candidate_type: str) -> bool:
        """Same prompt type used in last 10 min = stale."""

    def _success_scaling(self, recent_attempts: list, skill_id: str) -> int:
        """If last attempt at L3 failed, next must be L1."""
```

### Injection Rules (From PRD 02)

1. **Engage gate:** Multi-sentence replies in last 3 turns
2. **Spacing:** >= 3 turns since last skill injection
3. **Fatigue veto:** Short replies, "idk", "no" = skip
4. **Novelty:** Don't reuse prompt type within 10 minutes
5. **Success scaling:** Failed L3 -> next is L1
6. **Topic fit:** Active skill must match current topic naturally (this one uses an LLM call via SKILL.md)

---

## D5. Orchestration Integration

**What:** Wire D1-D4 into the existing conversation flow so every turn runs the full pipeline: safety -> route -> inject -> respond -> assess.

### Files to Modify

```
backend/app/services/claude_service.py     — Inject orchestration context into system prompt
backend/app/api/websocket.py               — Fire async assessment after response
backend/app/api/routes/voice.py            — Same
backend/app/api/routes/conversation.py     — Same
backend/app/services/dependencies.py       — Register new services
```

### claude_service.py Changes

The current system prompt builder assembles child context + character persona + engine rules. Add:

1. **Active skills context:** Current skill ledger state, recent attempts, success rates
2. **Module context:** If module router triggered, include module entry text and skill hooks
3. **Injection context:** If skill injector selected a prompt, include it as a "coaching objective" in the system prompt so Claude weaves it into the response naturally

```python
# In _build_system_prompt, add:
if module_context:
    prompt += f"\n\n## Active Module\n{module_context['name']}: {module_context['entry_text']}"
    prompt += f"\nSkill hooks available: {module_context['skill_hooks']}"

if skill_injection:
    prompt += f"\n\n## Coaching Objective (weave naturally)\n"
    prompt += f"Skill: {skill_injection['skill_name']}\n"
    prompt += f"Prompt to work in: {skill_injection['prompt_variant']}\n"
    prompt += f"Difficulty: L{skill_injection['difficulty']}\n"
    prompt += "Important: Make this feel like play, not a test."
```

### Orchestration Flow Per Turn

```
1. get_current_parent + verify_session_child          (auth — exists)
2. safety_service.check_pre(user_message)              (safety — exists)
3. module_router.should_route(history, child_context)  (NEW)
   → if yes: module_router.select_module(...)
4. skill_injector.should_inject(history, child_context) (NEW)
   → if yes: skill_injector.select_prompt(...)
5. claude_service.stream_conversation(                  (exists, enhanced context)
       ..., module_context=..., skill_injection=...
   )
6. persistence: create_turn, complete_turn              (exists)
7. asyncio.create_task(assessment_service.evaluate(...)) (NEW, non-blocking)
```

### Key Constraint

Steps 3 and 4 must be fast. They should be heuristic-first (no LLM call) with an optional LLM refinement only for skill-topic matching in step 4. Total added latency budget: <200ms for heuristics, <800ms if LLM call needed.

---

## D6. Parent Visibility (Flutter)

**What:** Let parents see what their child learned. Session history, skill progress, assessment results.

**Why:** Parents justify screen time through visible outcomes. If they can't see learning happened, the product has no retention loop for the paying user (the parent).

### Screens to Build

1. **Session History List** — `/api/v1/conversation/child/{child_id}/sessions` already exists. Surface it.
   - List of past sessions with date, character, turn count, skills practiced
   - Tap to see session detail

2. **Session Detail** — `/api/v1/conversation/session/{session_id}/turns` exists.
   - Scrollable conversation with redacted text
   - Skill badges on turns where assessment occurred
   - Assessment result (label + confidence) per skill attempt

3. **Skill Progress** — `/api/v1/profile/{child_id}/skills` exists.
   - Skill cards with current level (L1-L4)
   - Attempts count, success rate
   - "Last practiced" timestamp

### Flutter Files

```
lib/features/progress/
  domain/
    entities/skill_progress.dart
    repositories/progress_repository.dart
  data/
    datasources/progress_remote_datasource.dart
    repositories/progress_repository_impl.dart
  presentation/
    bloc/progress_bloc.dart
    pages/session_history_page.dart
    pages/session_detail_page.dart
    pages/skill_progress_page.dart
    widgets/skill_card.dart
    widgets/session_list_tile.dart
    widgets/assessment_badge.dart
```

### Navigation

```
ParentProfilePage
  └── "View Progress" per child
        ├── SessionHistoryPage (list)
        │     └── SessionDetailPage (turns + assessments)
        └── SkillProgressPage (skill cards)
```

---

## D7. Session Continuity (Flutter)

**What:** "Continue where you left off" instead of always creating a new session.

**Why:** Learning progression requires continuity. A child doing causal reasoning about dinosaurs yesterday should be able to pick up that thread today.

### Behavior

1. On HomePage "START ADVENTURE" tap:
   - Check `/api/v1/conversation/child/{child_id}/sessions?limit=1`
   - If recent session exists (< 24h, same character): offer "Continue" vs "New Adventure"
   - If no recent session or different character chosen: create new session

2. On ChatPage load:
   - If continuing: load last N turns from `/api/v1/conversation/session/{session_id}/turns`
   - Display them in chat history above the input area
   - Claude gets full context via existing conversation_history loading

### Backend Change

Add `character_id` filter to list_sessions_for_child (currently returns all). The Flutter app passes the selected character_id to filter.

```python
# In persistence_service.py
async def get_latest_session_for_child(
    self, child_id: str, character_id: str | None = None, max_age_hours: int = 24,
) -> dict | None:
```

---

## Implementation Order

| Step | Deliverable | Est. Effort | Depends On |
|------|-------------|-------------|------------|
| 1 | D1: Skill Template Library | 1 day | — |
| 2 | D2: Assessment Pipeline | 2-3 days | D1 |
| 3 | D3: Module Router + 5 modules | 2-3 days | D1 |
| 4 | D4: Skill Injector | 2 days | D1 |
| 5 | D5: Orchestration Integration | 2-3 days | D2, D3, D4 |
| 6 | D7: Session Continuity | 1 day | — |
| 7 | D6: Parent Visibility | 3-4 days | D2, D5 |

**Total: ~2-3 weeks for one engineer.**

Steps 1-4 can partially overlap (D3 and D4 are independent once D1 is done).
D6 and D7 are independent of each other.
D7 can start anytime (no backend learning engine dependency).

---

## What This Phase Does NOT Include

- **Prepared module content authoring at scale** — 5 starter modules is enough to prove the loop. Content expansion is a content team problem, not engineering.
- **Multi-model classifiers for assessment** — Single Claude call with SKILL.md is the v0 approach. Calibration and gold datasets are future work.
- **Parent notification service (FCM/email)** — The assessment data will be in the DB and visible in-app. Push notifications are a fast-follow.
- **Boredom detection / tone modulation** — Listed in Phase 7 of the original plan. Deferred.
- **Cost tracking per session** — Listed in Phase 7. Deferred.
- **Admin dashboard (React)** — Listed in original architecture. Deferred.
- **Offline mode** — Listed in PRD out-of-scope.

---

## Success Criteria

This phase is done when:

1. A child can have a conversation where the system naturally asks a skill-prompting question (not forced, woven into the topic)
2. The child's response is assessed asynchronously and the skill ledger updates
3. A parent can open the app and see: which skills were practiced, how the child scored, session history
4. Conversations last >6 turns because the module router prevents dead-ends
5. Returning to the app continues the previous session context

**The acid test:** Record a 10-turn conversation with a test child profile. At least 2 turns should contain invisible skill prompts. At least 1 assessment should update the skill ledger. The parent dashboard should show the result within 5 seconds of the conversation ending.

---

## Risks

| Risk | Mitigation |
|------|------------|
| Assessment latency adds to response time | Async-only. Never blocks the child's response. |
| Module transitions feel jarring | Bridge text + child choice ("want to do a mystery or a silly game?") |
| Skill injection breaks the "friend" persona | System prompt says "weave naturally, make it feel like play" + novelty/fatigue checks prevent over-coaching |
| Claude structured output doesn't follow assessment schema | Pydantic validation + fallback to "uncertain" label |
| Module library is too small to feel varied | 5 modules with 2-3 branches each = ~15 paths. Enough for weeks of varied play for one child. |
