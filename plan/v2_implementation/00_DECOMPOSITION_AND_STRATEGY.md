# V2 Decomposition and Execution Strategy

## Problem Decomposition

The Phase 2 problem splits into four implementation domains:

1. **Learning primitives**
   - Skill catalog and prompt templates
   - Canonical skill IDs, difficulty levels, and prompt types
2. **Learning loop runtime**
   - Skill injection selection
   - Async assessment and ledger updates
3. **Adaptive orchestration**
   - Module routing
   - Turn-level orchestration state and context handoff
4. **Productization**
   - Parent-visible outcomes
   - Session continuity, metrics, reliability, and ops hardening

## Current State (Baseline)
- Conversation, auth, safety, persistence, and character layers are working.
- Orchestration abstraction exists, but adaptive tutoring behaviors are mostly TODO/stub.
- Assessment data is recorded (create_assessment + record_skill_attempt), but the evaluation step (run_assessment) is never called — ledger updates use self-reported LLM confidence.
- Five SKILL.md prompt files exist under `app/skills/*/` but are not loaded at runtime.
- `app/prompts/CLAUDE.md` (7.5KB orchestrator prompt) exists but is not used — `_build_system_prompt()` builds inline.
- MCP tools `UpdateChildProfile`, `SelectPreparedModule`, `NotifyParent` are mocks; only `RecordSkillAttempt` is functional.

## Architectural Decision: Single-Agent First, Selective Subagents

The AUDIT.md identified two paths: Option A (single-agent) and Option B (coordinated subagents). We commit to a **hybrid approach**:

- **Milestone 1:** Stay single-agent. Implement skill catalog, assessment evaluation, and ledger gating within the existing ClaudeService. Add a basic token budget check. This is the fastest path to a working learning loop.
- **Milestone 2:** Introduce the first subagent — assessment as an async separate call. Module routing and skill injection remain heuristic-driven (prompt instructions + deterministic gates in code), not separate LLM calls.
- **Milestone 3-4:** Evaluate whether module routing or skill injection need their own LLM calls based on quality data from Milestone 1-2 metrics. Only promote to subagent if heuristics prove insufficient.

**Rationale:** Separate LLM calls add latency and cost. The assessment subagent is the strongest candidate because it runs async (no latency impact) and self-reported confidence is the weakest link. Module routing and skill injection can be adequately handled by deterministic gates + prompt instructions until data proves otherwise.

## Existing Assets to Build On

| Asset | Location | Status | Milestone |
|-------|----------|--------|-----------|
| SKILL.md prompt files | `app/skills/*/SKILL.md` (5 files) | Written, not loaded | M1: assessment, M2: module_router, skill_injector |
| CLAUDE.md orchestrator prompt | `app/prompts/CLAUDE.md` | Written, not loaded | M1: evaluate whether to load vs inline |
| `run_assessment()` stub | `claude_service.py` | Returns mock | M1: implement |
| `route_to_module()` stub | `claude_service.py` | Returns None | M2: implement with heuristics |
| `inject_skill()` stub | `claude_service.py` | Returns input unchanged | M2: implement with deterministic gates |
| Assessment persistence | `websocket.py`, `voice.py` | Writes self-reported data | M1: add evaluation step before write |
| `SelectPreparedModule` MCP tool | `mcp_tools.py` | Returns None | M2: implement |
| `energy_history` tracking | `mcp_tools.py` | Stores up to 20 readings | M2: consume in module routing |

## Milestone Strategy

### Milestone 1: Core Learning Loop
Build a deterministic first version of "inject -> assess -> update ledger" with minimal moving parts. Include basic token budget check since Milestone 2 will add prompt context.

### Milestone 2: Adaptive Orchestration
Introduce module routing + contextual skill selection to improve engagement and quality. First async subagent (assessment) goes live here.

### Milestone 3: Parent Experience + Continuity
Surface learning outcomes and preserve session continuity in app flows.

### Milestone 4: Hardening + Scale
Add quality controls, observability, token/cost/latency governance, and fallback behaviors.

## Guardrails
- Keep child response latency stable: assessment runs async, module routing is heuristic-first.
- Use schema-first contracts for all new payloads.
- Preserve the protocol-based orchestration adapter interface — don't couple to Claude-specific APIs.
- Add tests per milestone before expanding scope.
- Token budget awareness from Milestone 1 onward — every new prompt context addition must account for budget.

## Exit Criteria for Phase 2
- Skill prompts happen intentionally and measurably.
- Assessments evaluate skill demonstration with rubric (not just self-reported confidence).
- Ledger updates only when evaluated confidence passes threshold.
- Conversations maintain engagement with module routing fallback.
- Parents can view progress clearly.
- The system is observable and safe to iterate.
