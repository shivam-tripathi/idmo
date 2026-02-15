# Milestone 4: Hardening, Observability, and Scale Readiness

## Objective
Make the learning engine reliable under real usage with measurable quality, bounded cost/latency, and clear operational targets.

## In Scope
- Token budget refinement and context compression
- Conversation quality metrics logging
- Latency and failure instrumentation per pipeline stage
- Provider fallback strategy (preserving orchestration adapter interface)
- Memory opt-out improvement (ephemeral session history, if data warrants)
- Regression test suite for core learning loop
- SLO definitions and monitoring

## Out of Scope
- Full BI/reporting stack
- Enterprise multi-tenant feature set
- Prompt A/B testing framework (P2 — future)

## Dependencies on Prior Milestones
- Token budget check (Milestone 1) — refine and add compression
- Telemetry fields (Milestone 2) — consume for quality metrics
- Assessment subagent (Milestone 2) — monitor cost and latency
- Memory opt-in documentation (Milestone 3) — evaluate if ephemeral history is needed based on user feedback

## Implementation Tasks

### 1. Token budget refinement and context compression
- Extend Milestone 1's `_estimate_token_count()` with more accurate tokenizer (tiktoken or provider-specific)
- Add conversation history summarization: every N turns (configurable, default 5), compress older turns into a summary
- Store summary in session document for reuse across turns
- Cache system prompt per character (character persona doesn't change within a session)
- Target: system prompt + history + user message < 80% of model context window

### 2. Conversation quality metrics
Compute and store per-session metrics (new `session_metrics` field on session document):
- `avg_child_msg_length`: Average word count of child messages
- `skill_injection_rate`: Injections attempted / total turns
- `injection_acceptance_rate`: Injections where child engaged / injections attempted (from Milestone 2 telemetry)
- `energy_trend`: Slope of energy_history over session
- `assessment_confidence_avg`: Mean evaluated confidence across session assessments
- `turn_count`: Total turns in session
- Compute at session end (or every 10 turns for long sessions)

### 3. Latency and failure instrumentation
Add timing and error tracking per pipeline stage:
- STT transcription duration
- System prompt build duration
- LLM first-token latency
- LLM total stream duration
- Assessment subagent duration (async, tracked separately)
- Safety check duration (pre + post)
- Persistence write duration
- Log as structured metrics (JSON) for aggregation
- Track error rates per stage: safety blocks, parse failures, LLM timeouts, assessment fallbacks

### 4. Provider fallback strategy
- The codebase already has a protocol-based orchestration abstraction — build on it
- Define fallback chain: primary provider → secondary provider → graceful degradation
- Graceful degradation = continue conversation without assessment/injection (safety + basic response only)
- Add circuit breaker: if primary provider fails N times in M minutes, switch to secondary
- Fallback preserves conversation state — no lost turns
- Per architectural decision (00_DECOMPOSITION): this works within single-agent model; no multi-subagent failover needed yet

### 5. Memory opt-out improvement (conditional)
- Review Milestone 3 user feedback on memory-opted-out experience
- If data shows significant user friction: implement ephemeral in-memory history
  - Store conversation turns in server-side session cache (Redis or in-process dict)
  - Clear on session end or app disconnect
  - Never persisted to MongoDB
  - Enables basic personalization within a session without permanent storage
- If data shows opt-out is rare and users are fine: skip this, keep documentation-only approach

### 6. Regression test suite
End-to-end test scenarios:
- **Normal tutoring flow:** Message → response with skill injection → assessment trigger → evaluation → ledger update
- **Safety-block flow:** Unsafe message → blocked → safe response → no assessment
- **Parse-fallback flow:** Malformed LLM response → fallback parsing → uncertain assessment → no ledger update
- **Memory-opt-out flow:** Message with memory disabled → response works → no text persisted → no history on next turn
- **Module routing flow:** Low-energy conversation → module routed → bridge text delivered → module context in prompt
- **Token overflow flow:** Long conversation → budget exceeded → history truncated → response still valid
- **Provider fallback flow:** Primary timeout → secondary used → conversation continues

### 7. SLO definitions
Define operational targets and alerting thresholds:

| Metric | Target | Alert Threshold |
|--------|--------|-----------------|
| Response latency (p95) | < 3s | > 5s for 5min window |
| Assessment evaluation latency (p95) | < 5s | > 8s |
| Assessment fallback rate | < 10% | > 25% |
| Safety block false positive rate | < 5% | > 15% |
| LLM parse failure rate | < 5% | > 10% |
| Token budget overflow rate | < 2% | > 5% |
| Skill injection acceptance rate | > 50% | < 30% over 100 injections |

- Store SLO config in `app/config.py`
- Log violations to structured logger
- For MVP: log-based alerts, not a full monitoring stack

## Acceptance Criteria
- System remains responsive under expected load envelope (concurrent sessions TBD based on infrastructure).
- Learning loop failures are detectable from logs within 5 minutes.
- Provider failover preserves baseline conversation functionality.
- All 7 regression test scenarios pass.
- SLO metrics are computed and logged per session.
- Token budget is enforced with compression — no silent context overflow.

## Risks and Mitigations
- **Risk:** Token/cost blow-up as context grows
  **Mitigation:** Strict budgets + summary compression + per-session cost logging.
- **Risk:** Hidden quality degradation
  **Mitigation:** SLO metrics with alerting thresholds. Injection acceptance rate is the leading indicator — if it drops, prompts need tuning.
- **Risk:** Provider fallback masks underlying issues
  **Mitigation:** Log every fallback event with reason. Alert if fallback rate exceeds threshold. Don't let fallback become the default silently.
- **Risk:** Ephemeral memory adds server-side state management complexity
  **Mitigation:** Only implement if data justifies. Use simple dict with TTL eviction, not a full caching layer.
