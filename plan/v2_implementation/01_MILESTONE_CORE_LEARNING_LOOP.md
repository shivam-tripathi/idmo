# Milestone 1: Core Learning Loop

## Objective
Implement the minimum production-worthy learning loop: skill catalog, rubric-based assessment evaluation, and confidence-gated ledger updates.

## In Scope
- Skill catalog + prompt template library (small curated set)
- Assessment evaluation service (replaces self-reported confidence with rubric-based scoring)
- Async assessment evaluation wired into text, voice, and websocket flows
- Confidence-threshold ledger updates (evaluated, not self-reported)
- Basic token budget check (foundation for Milestone 2 prompt growth)
- Tests for happy path and fallback path

## Out of Scope
- Module routing (Milestone 2)
- Advanced prompt novelty/fatigue logic (Milestone 2)
- Parent UI pages (Milestone 3)
- Promoting assessment to a separate LLM call (Milestone 2)

## Existing Assets

These already exist and must be integrated, not duplicated:

| Asset | What exists | What to do |
|-------|-------------|------------|
| `app/skills/assessment/SKILL.md` | Assessment rubric prompt with evidence categories | Load and use as evaluation prompt |
| `app/skills/skill_injector/SKILL.md` | Skill injection examples and strategies | Reference for catalog skill IDs |
| `run_assessment()` in `claude_service.py` | Stub returning mock data | Implement with real evaluation logic |
| `create_assessment()` + `record_skill_attempt()` | Called from websocket.py + voice.py when `should_assess=True` | Keep as persistence layer; add evaluation step *before* calling these |
| `AgentResponse.should_assess` | Existing field in structured output | Continue using as trigger signal |

## Implementation Tasks

### 1. Create skill catalog (`app/skills/skill_catalog.py`)
- Define `SkillDefinition` Pydantic model with canonical fields: `skill_id`, `name`, `description`, `age_range`, `prompt_types`, `difficulty_levels`
- Populate `SKILL_CATALOG` dict with initial curated set (6-8 skills from existing SKILL.md references: pattern_recognition, causal_reasoning, comparison, structural_thinking, hypothesis_testing, perspective_taking)
- Add `get_skill(skill_id)` and `get_skills_for_age(age)` helpers

### 2. Create prompt templates (`app/skills/prompt_templates.py`)
- Define templates per skill, per difficulty level, per prompt type
- Templates are string fragments the orchestrator can embed in context
- Reference existing patterns from `app/skills/skill_injector/SKILL.md`

### 3. Implement assessment evaluation in `run_assessment()`
- Load assessment rubric from `app/skills/assessment/SKILL.md`
- In Milestone 1: evaluate within the same ClaudeService (not a separate LLM call) — use structured output parsing against the rubric
- Return evaluated result with fields: `label` (demonstrated/partial/not_demonstrated/uncertain), `evaluated_confidence` (0.0-1.0), `evidence`, `should_update_ledger`
- Fallback: if evaluation parsing fails, return `label: "uncertain"`, `should_update_ledger: false`

### 4. Wire evaluation into assessment flow
Current flow (websocket.py, voice.py):
```
if should_assess and skill_attempted:
    create_assessment(...)        # writes raw data
    record_skill_attempt(...)     # writes self-reported confidence
```

New flow:
```
if should_assess and skill_attempted:
    evaluated = await run_assessment(...)   # evaluate with rubric
    create_assessment(..., evaluation=evaluated)   # writes evaluated data
    if evaluated["should_update_ledger"]:
        record_skill_attempt(..., confidence=evaluated["evaluated_confidence"])
```

Apply to: `api/websocket.py`, `api/routes/voice.py`. conversation.py does not currently trigger assessment — keep it that way for now.

### 5. Add basic token budget check
- Add `_estimate_token_count(system_prompt, messages)` to ClaudeService (char/4 heuristic)
- If estimated tokens > configurable threshold (default 3000), truncate oldest conversation history turns
- Log warning when truncation happens
- This prevents silent context overflow as Milestone 2 adds more prompt sections

### 6. Add tests
- Unit test: assessment evaluation parsing (valid response, malformed response, fallback)
- Unit test: ledger update gating (above threshold → update, below → skip, uncertain → skip)
- Unit test: token budget truncation
- Integration test: end-to-end turn with assessment trigger → evaluation → ledger write

## API/Data Contracts

Assessment evaluation result (returned by `run_assessment()`):
```python
{
    "skill_id": str,
    "skill_name": str,
    "label": "demonstrated" | "partial" | "not_demonstrated" | "uncertain",
    "evaluated_confidence": float,  # 0.0-1.0, from rubric evaluation
    "evidence": str,
    "should_update_ledger": bool,   # True only when label != "uncertain" and confidence >= threshold
}
```

Note: The existing `AgentResponse.should_assess` field (trigger signal) is distinct from the evaluation result's `should_update_ledger` (gating signal). `should_assess` means "this turn is worth evaluating"; `should_update_ledger` means "the evaluation produced a confident-enough result to change the ledger."

## Acceptance Criteria
- At least one turn can produce a rubric-evaluated assessment document asynchronously.
- Ledger updates only when evaluated confidence meets threshold (not self-reported).
- Evaluation fallback to `uncertain` on parse failure — no silent bad data.
- No increase in perceived child response latency (evaluation runs after response is sent).
- Token budget check prevents context overflow with warning log.

## Risks and Mitigations
- **Risk:** Malformed model output from evaluation
  **Mitigation:** Strict schema + fallback to `uncertain` label. Never update ledger on parse failure.
- **Risk:** Noisy ledger updates
  **Mitigation:** Confidence gating + evidence requirement + `uncertain` default.
- **Risk:** Existing assessment persistence code diverges from new evaluation flow
  **Mitigation:** Keep `create_assessment()` and `record_skill_attempt()` as the write layer; evaluation is a new step *before* the write, not a replacement of it.
