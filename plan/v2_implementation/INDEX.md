# V2 Implementation Milestones Index

This folder contains a decomposed implementation plan for the Learning Engine in incremental milestones.

## Read Order
1. `00_DECOMPOSITION_AND_STRATEGY.md` — problem split, architectural decision, existing assets
2. `01_MILESTONE_CORE_LEARNING_LOOP.md` — skill catalog, assessment evaluation, ledger gating
3. `02_MILESTONE_ADAPTIVE_ORCHESTRATION.md` — module routing, skill injection gates, async subagent
4. `03_MILESTONE_PARENT_EXPERIENCE_AND_CONTINUITY.md` — Flutter progress UI, session continuity
5. `04_MILESTONE_HARDENING_AND_SCALE.md` — SLOs, metrics, compression, fallback, regression tests

## Existing Context
- `AUDIT.md` — architecture and implementation audit (with additional findings from codebase validation)
- `PHASE_02_LEARNING_ENGINE.md` — original full phase proposal

## Mapping: Phase 2 Deliverables → Milestones

| Phase 2 Deliverable | Milestone |
|---------------------|-----------|
| D1. Skill Template Library | M1 (tasks 1-2) |
| D2. Assessment Pipeline (Async) | M1 (tasks 3-4), M2 (task 6 — promotes to subagent) |
| D3. Module Router | M2 (tasks 1-3) |
| D4. Skill Injector | M2 (tasks 4-5) |
| D5. Orchestration Integration | M2 (task 5 — prompt wiring) |
| D6. Parent Visibility (Flutter) | M3 (tasks 4-9) |
| D7. Session Continuity (Flutter) | M3 (tasks 2, 8) |
| Token budget (from AUDIT P0) | M1 (task 5 — basic), M4 (task 1 — compression) |
| Quality metrics (from AUDIT P0) | M2 (task 7 — telemetry), M4 (task 2 — aggregation) |
| SLOs and observability | M4 (tasks 3, 7) |

## Architectural Decision
**Hybrid approach:** Single-agent with selective subagent promotion. Assessment becomes the first async subagent in M2. Module routing and skill injection stay heuristic/deterministic unless quality data proves otherwise. See `00_DECOMPOSITION_AND_STRATEGY.md` for rationale.

## Delivery Principle
Ship each milestone behind stable contracts (schemas/services) and verify with targeted API + integration tests before moving to the next milestone.
