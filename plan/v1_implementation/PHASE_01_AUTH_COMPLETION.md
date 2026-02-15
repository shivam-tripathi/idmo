# Phase 1 Completion: Parent Auth, Child Management & Route Protection

**Status:** Complete
**Date:** 2026-02-15
**Scope:** Backend (FastAPI) + Flutter app auth screens

---

## What Was Planned

Add parent authentication and child ownership to a backend that had zero auth.
Email/password + JWT. Google SSO and phone auth were explicitly deferred.

## What Was Delivered

Everything in the plan, plus significant extensions driven by product needs.

### Backend — New Files

| File | Lines | Purpose |
|------|-------|---------|
| `app/schemas/auth_models.py` | 113 | RegisterRequest (with password complexity), LoginRequest, GoogleLoginRequest, RefreshRequest, LogoutRequest, TokenResponse, ParentResponse, ChildSummary, CreateChildRequest, AuthMethod, ParentDocument |
| `app/services/auth_service.py` | 72 | hash_password, verify_password, verify_google_token, create_access_token, create_refresh_token, decode_token |
| `app/api/deps.py` | 149 | 3-tier access control: get_current_parent (Tier 1), verify_child_ownership + verify_session_child (Tier 2), require_admin (Tier 3), get_current_parent_ws |
| `app/api/routes/auth.py` | 294 | POST /register, /login, /google, /refresh, /logout; GET /me |
| `app/api/routes/children.py` | 126 | POST / (create with atomic rollback), GET / (list), GET /{child_id} |
| `app/schemas/common_responses.py` | 11 | SuccessResponse, MessageResponse |
| `app/limiter.py` | 5 | slowapi rate limiter setup |
| `app/utils/mongo_docs.py` | 17 | _id stripping helpers |

### Backend — Modified Files

| File | Change |
|------|--------|
| `requirements.txt` | +passlib[bcrypt], python-jose[cryptography], email-validator, google-auth, slowapi |
| `app/config.py` | +jwt_secret (validated at startup), jwt_algorithm, token expiry, google_client_id, allow_origins, model_validator |
| `app/schemas/db_models.py` | +parent_id, +name on ChildDocument |
| `app/schemas/__init__.py` | +auth model exports, +common_responses |
| `app/db/mongo.py` | +parents indexes (parent_id unique, email unique), +children.parent_id index, +refresh_tokens (token_hash unique + TTL) |
| `app/api/routes/conversation.py` | All 10 endpoints: +get_current_parent dep, +verify_child_ownership or verify_session_child. Session/child mismatch closed. |
| `app/api/routes/profile.py` | All endpoints: +auth dep, +ownership. create_profile links child to parent. delete_profile cascades + removes from parent.child_ids. |
| `app/api/routes/voice.py` | +auth dep, +verify_session_child. Refactored to use DI for persistence/claude_service. |
| `app/api/routes/admin.py` | GET characters/character = parent-auth. POST/PUT/DELETE = require_admin. |
| `app/main.py` | +auth/children routers. WebSocket: token query param + JWT validation + child ownership + session-child binding. CORS from config. Rate limiting middleware. Global error handler. |
| `scripts/seed_demo_data.py` | +seed_parent() with demo@idmo.dev/demo1234, is_admin=True, auth_methods array. +parent option in --only. |
| `Makefile` | +seed-parent target |

### Flutter App — Auth Screens (Built Beyond Original Plan Scope)

| Screen | Purpose |
|--------|---------|
| LoginPage | Email/password + Google Sign-In |
| RegisterPage | Parent registration |
| OnboardingPage | First child profile setup (name, age, interests) |
| ParentProfilePage | View parent info, list children, switch active child, add child, logout |

Auth state managed via AuthBloc with states: initial, loading, unauthenticated, onboardingRequired, authenticated, error.

### Extensions Beyond Original Plan

| Extension | Rationale |
|-----------|-----------|
| Google SSO | Was "deferred" in plan but implemented with full account merging and multi-auth method tracking (auth_methods array) |
| Refresh token DB rotation | Plan had stateless JWTs. Added refresh_tokens collection with SHA-256 hashing and TTL for revocability |
| Rate limiting (slowapi) | 5 req/min register, 10 req/min login |
| Password complexity | Uppercase + lowercase + digit + special char (plan said "min 8") |
| Logout with token revocation | Not in plan |
| JWT secret startup validation | Fails fast if jwt_secret is missing or default |
| Session/child mismatch fix | verify_session_child prevents cross-child session access |
| Atomic child creation with rollback | children.py rolls back on failure |

---

## Access Control Architecture

Three tiers, documented in `app/api/deps.py`:

```
Tier 1: Parent-scoped — Depends(get_current_parent)
  Auth only, no child context.
  /auth/me, /children/*, /admin/characters (read)

Tier 2: Child-scoped — verify_child_ownership() or verify_session_child()
  Auth + parent owns the child (or the session's child).
  /conversation/*, /profile/*, /voice/*, WebSocket

Tier 3: Admin-scoped — Depends(require_admin)
  Auth + is_admin flag.
  /admin/characters (write)
```

---

## Database State

### Collections

| Collection | Indexes | Purpose |
|------------|---------|---------|
| parents | parent_id (unique), email (unique) | Parent accounts |
| children | child_id (unique), parent_id | Child profiles |
| sessions | (child_id, last_message_at), created_at | Conversation sessions |
| turns | (session_id, created_at), message_id (unique), expires_at (TTL) | Conversation turns |
| assessments | (child_id, skill_id, created_at) | Skill assessments |
| characters | id (unique), is_active, name, (age_band_min, age_band_max), created_at | AI character personas |
| refresh_tokens | token_hash (unique), expires_at (TTL) | Revocable refresh tokens |

### Parent Document Shape
```
parent_id, email, hashed_password (nullable for SSO-only),
name, relationship, preferred_language, timezone,
is_admin, is_active, child_ids: [str],
auth_methods: [{ method_type, provider_id, metadata, linked_at }],
created_at, updated_at
```

---

## What's NOT Done (Known Gaps)

1. **No production test suite** — only test_setup.py with basic validation
2. **Subagent TODOs in claude_service.py** — assessment, module router, skill injector are stubs
3. **MCP tools have mock implementations** — UpdateChildProfile, SelectPreparedModule, NotifyParent
4. **No conversation history UI** in Flutter
5. **No session continuity** — app creates new session each time
6. **Module selection algorithm** not implemented
7. **Notification service** not integrated (FCM/email)

---

## File Manifest (Full Backend)

```
backend/
  app/
    api/
      deps.py                    (149 lines) — 3-tier auth dependencies
      websocket.py               (312 lines) — WS handler with auth
      routes/
        auth.py                  (294 lines) — register, login, google, refresh, logout, me
        children.py              (126 lines) — CRUD with ownership
        conversation.py          (349 lines) — 10 endpoints, all auth'd
        profile.py               (267 lines) — child profile with auth
        voice.py                 (126 lines) — audio pipeline with auth
        admin.py                 (55 lines)  — character management
        health.py                (28 lines)  — public health check
    db/
      mongo.py                   (83 lines)  — connection + 7 collection indexes
    schemas/
      auth_models.py             (113 lines)
      db_models.py               (99 lines)
      structured_outputs.py      (165 lines)
      character.py               (69 lines)
      common_responses.py        (11 lines)
      __init__.py                (58 lines)
    services/
      auth_service.py            (72 lines)
      claude_service.py          (390 lines)
      persistence_service.py     (332 lines)
      safety_service.py          (206 lines)
      character_service.py       (109 lines)
      audio_factory.py           (74 lines)
      dependencies.py            (34 lines)
      gemini_audio_service.py
      openai_audio_service.py
      tts_service.py
    tools/
      mcp_tools.py               (394 lines) — 4 tools (mock implementations)
    skills/                      — SKILL.md templates (not yet populated)
    config.py                    (99 lines)
    limiter.py                   (5 lines)
    logger.py                    (27 lines)
    main.py                      (170 lines)
    utils/
      mongo_docs.py              (17 lines)
  scripts/
    seed_demo_data.py            (232 lines)
  requirements.txt               (24 lines)
  Makefile                       (80 lines)
  .env.example                   (10 lines)
  test_setup.py                  (157 lines)
```

**Total backend application code: ~4,300 lines**
