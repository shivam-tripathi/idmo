# Milestone 3: Parent Experience and Session Continuity

## Objective
Expose learning outcomes to parents and ensure child sessions continue naturally across app usage.

## In Scope
- Parent-facing progress APIs consumption in Flutter
- Session history and per-session detail surfaces
- Skill progress visualization
- Continue-vs-new-session behavior in child entry flow
- Document memory opt-in trade-off

## Out of Scope
- Push notification campaigns
- Advanced analytics dashboards
- Notification service integration (FCM/email)

## Implementation Tasks

### 1. Backend: Progress API enhancements
- Add `character_id` filter param to `GET /child/{child_id}/sessions` in `conversation.py` (currently returns all sessions unfiltered)
- Ensure skill ledger endpoint returns stable payload shape with evaluated assessments (from Milestone 1)
- Add `GET /child/{child_id}/skill-summary` endpoint: aggregated skill levels with last assessed date, total attempts, current confidence — derived from ledger data

### 2. Backend: Session continuity support
- Add `GET /child/{child_id}/latest-session` endpoint: returns the most recent session if it's compatible for continuation
- Compatibility criteria:
  - Session age < 24 hours (configurable via `session_max_age_hours` in config.py)
  - Same character_id as currently selected
  - Session not explicitly ended by user
- Return session doc + last 5 turns for preview, or `null` if no compatible session

### 3. Backend: Document memory opt-in trade-off
- Add clear documentation in API response when memory is opted out:
  - `GET /child/{child_id}` response should include `memory_opt_in` status and a note that personalization is limited when opted out
- This addresses AUDIT.md finding #8 — for now, document the trade-off rather than implement ephemeral in-memory history (that's a Milestone 4 consideration if data shows it matters)

### 4. Flutter: Progress repository + datasource
- Create `ProgressRepository` and `ProgressRemoteDatasource` following existing patterns (see `AuthBloc` / auth datasource from Phase 1)
- Models: `SessionSummary`, `SessionDetail`, `SkillProgress`, `AssessmentSummary`
- Wire to backend progress endpoints with auth token

### 5. Flutter: Session history page
- List of child's past sessions with: character avatar, date, turn count, skills assessed
- Tap to open session detail
- Filter by character (using character_id filter from task 1)
- Accessible from `ParentProfilePage` (existing)

### 6. Flutter: Session detail page
- Show session turns (conversation transcript if memory opted in, or "Memory not enabled" placeholder)
- Show assessments made during session with skill name, label, confidence
- Show module routing events if any

### 7. Flutter: Skill progress page/cards
- Visual representation of child's skill levels (from skill-summary endpoint)
- Per-skill: name, current confidence level (bar/ring), total attempts, trend indicator
- Accessible from `ParentProfilePage`

### 8. Flutter: Session continuity flow
- On entering chat (after character selection):
  1. Check `GET /child/{child_id}/latest-session`
  2. If compatible session exists: show "Continue where you left off?" with preview of last few messages
  3. If user accepts: load session, preload recent turns into chat
  4. If user declines or no compatible session: create new session (current behavior)
- Use existing `ChatBloc` or create `SessionContinuityBloc` depending on complexity

### 9. Flutter: Navigation integration
- New pages must integrate with existing navigation (GoRouter or Navigator pattern from Phase 1)
- Add entries to `ParentProfilePage`: "Session History" and "Skill Progress" navigation items
- Ensure auth state is checked on all new pages (existing pattern from Phase 1)

## Acceptance Criteria
- Parent can see sessions, assessed skill attempts, and current skill levels.
- Session history filterable by character.
- Child can continue a recent compatible session without losing context.
- Stale sessions (>24h or different character) don't offer continuation.
- Memory opt-in status is visible and trade-off is documented in API.
- No auth/ownership regressions in progress endpoints.

## Risks and Mitigations
- **Risk:** Response shape drift between backend and app
  **Mitigation:** Typed Pydantic response models on backend; typed Dart models on Flutter. Add one integration test with fixture payload per endpoint.
- **Risk:** Stale session continuation produces incoherent conversation
  **Mitigation:** 24-hour max-age threshold (configurable), character match check, preload last turns so LLM has context.
- **Risk:** Memory-opted-out children have empty session detail pages
  **Mitigation:** Show clear "Memory not enabled" state with explanation, not a broken empty page. Offer to enable memory from the detail view.
