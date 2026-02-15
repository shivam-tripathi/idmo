# Milestone 2: Adaptive Orchestration

## Objective
Improve conversation durability and tutoring quality through module routing, skill injection gates, and the first async subagent (assessment).

## In Scope
- Module router service (heuristic-first, not a separate LLM call)
- `modules` collection in MongoDB with seed data and indexes
- Skill injector service with spacing/fatigue/novelty gates (deterministic)
- Orchestration context wiring into response generation (token-budget-aware)
- Promote assessment evaluation to async separate LLM call
- Telemetry fields for learning loop observability

## Out of Scope
- Full dynamic module authoring pipeline
- Promoting module routing or skill injection to separate LLM calls (evaluate post-Milestone 2 based on quality data)
- Parent-facing UI (Milestone 3)

## Existing Assets

| Asset | Location | What to do |
|-------|----------|------------|
| `route_to_module()` stub | `claude_service.py` | Implement with heuristic logic |
| `inject_skill()` stub | `claude_service.py` | Implement with deterministic gates |
| `app/skills/module_router/SKILL.md` | Module routing criteria | Use as reference for heuristic design; load if/when promoting to subagent |
| `app/skills/skill_injector/SKILL.md` | Injection strategy | Use as reference for gate design |
| `SelectPreparedModule` MCP tool | `mcp_tools.py` | Implement actual selection logic |
| `energy_history` | `mcp_tools.py` (up to 20 readings) | Consume in module routing decisions |
| `AgentResponse.module_id` | `structured_outputs.py` | Already in schema; populate when module is routed |
| Token budget check | From Milestone 1 | Extend to account for new prompt sections |

## Implementation Tasks

### 1. Add `modules` collection to MongoDB
- Add to `db/mongo.py ensure_indexes()`:
  - `modules.module_id` (unique)
  - `modules.is_active`
  - `modules.age_range`
  - `modules.interests` (for interest-matching queries)
- Define module document shape:
  ```
  module_id: str
  name: str
  description: str
  activity_type: str ("story_game", "quiz", "creative_prompt", "exploration", ...)
  age_range: [min, max]
  interests: [str]    # matching tags
  energy_floor: int   # minimum energy to start
  estimated_turns: int
  bridge_text: str    # transition prompt from free conversation
  is_active: bool
  created_at: datetime
  ```

### 2. Seed starter modules
- Add `seed_modules()` to `scripts/seed_demo_data.py`
- 6-8 starter modules covering common interest × age band combinations
- Add "modules" to `--only` options

### 3. Implement `ModuleRouterService` (heuristic-first)
- New file: `app/services/module_router_service.py`
- Consumes: child profile (age, interests), `energy_history` (from turn metadata), recent session topics, current session turn count
- Detection heuristics:
  - **Thin-initiator:** Turn count < 3 and child messages are short (< 10 words avg)
  - **Engagement drop:** Energy trend declining over last 3+ turns (from `energy_history`)
- Selection logic: Match modules by interests + age range + energy floor, exclude recently used (last 3 sessions), prefer novel
- Returns: `module_id` and `bridge_text`, or `None` for free conversation
- Wire into `route_to_module()` in `claude_service.py` (replace stub)

### 4. Implement `SkillInjectorService` (deterministic gates)
- New file: `app/services/skill_injector_service.py`
- **should-inject gate:**
  - Energy >= 6 (from latest turn)
  - >= 3 turns since last injection (track in session metadata)
  - Not in an active module transition
  - Active skills available for child's age
- **Prompt variant selection:** Pick from `prompt_templates.py` (Milestone 1), select difficulty based on recent outcomes from skill ledger
- **Output:** Skill context string to embed in system prompt, or `None` if gate rejects
- Wire into `inject_skill()` in `claude_service.py` (replace stub)
- This does NOT make a separate LLM call — it adds context to the main prompt

### 5. Wire orchestration context into prompt builder
- Extend `_build_system_prompt()` with two new optional sections:
  - `module_context`: Active module name, objective, bridge text (if module routed)
  - `skill_injection_context`: Skill to target, difficulty, prompt variant (if injection approved)
- **Token budget:** Use Milestone 1's `_estimate_token_count()` to verify the expanded prompt fits. If over budget, drop `skill_injection_context` first (module context takes priority), then truncate history.

### 6. Promote assessment to async subagent
- Refactor `run_assessment()` to make a separate LLM call using the `app/skills/assessment/SKILL.md` prompt
- Run via `asyncio.create_task()` — fire-and-forget after response is sent
- Add timeout (5s) and fallback to Milestone 1's inline evaluation on failure
- This is the first real subagent in the system

### 7. Add telemetry fields to turn metadata
Store in turn document (alongside existing mode, energy_level, etc.):
- `injection_attempted: bool` — did the skill injector approve an injection?
- `injection_skill_id: str | null` — which skill was targeted?
- `injection_accepted: bool | null` — did the LLM actually include it in response? (check `skill_attempted` in response)
- `module_routed: str | null` — module_id if routing occurred
- `module_trigger: str | null` — "thin_initiator" | "engagement_drop" | null

These go in the existing turn `meta` dict — no new collection needed.

## Acceptance Criteria
- Conversations consistently reach target turn depth in low-initiative scenarios (module routing kicks in).
- Injected skill prompts obey spacing/fatigue constraints (deterministic, testable).
- Module routing decisions are explainable from persisted telemetry metadata.
- Assessment evaluation runs as a true async subagent without blocking response delivery.
- Token budget remains within bounds even with module + injection context added.

## Risks and Mitigations
- **Risk:** Forced/jarring module transitions
  **Mitigation:** Bridge-text templates with child choice framing ("Want to try something fun?" not "Now we're doing a quiz").
- **Risk:** Over-coaching from aggressive injection
  **Mitigation:** Hard injection throttle (max 1 per 3 turns), energy floor gate, refusal detection (if child ignores injection twice, back off).
- **Risk:** Async assessment subagent adds cost
  **Mitigation:** Only fires when `should_assess=True` (not every turn). Timeout + fallback to inline evaluation. Monitor per-session cost in Milestone 4.
- **Risk:** Module + injection context blows token budget
  **Mitigation:** Graceful degradation — drop injection context first, then history truncation. Never exceed budget silently.
