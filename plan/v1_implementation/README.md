# IDMO Engine v1 Implementation - Master Plan

## Overview
This directory contains detailed phase-wise implementation documentation for the Interest-Driven Microskill Orchestration (IDMO) Engine v1.

## Architecture Summary
- **Frontend:** Flutter mobile app (Clean Architecture, feature-first, flutter_bloc)
- **Backend:** Python FastAPI service with Claude Agent SDK
- **Communication:** WebSocket/SSE for real-time streaming
- **AI Model:** Claude (Anthropic API)
- **Storage:** Hybrid (local-first + remote sync)

## Phase Documents

### Phase 1: Core Infrastructure ✓
**Status:** Complete
- Flutter app skeleton with Clean Architecture
- Core folder structure and dependencies
- Git repository initialized

### [Phase 2: Backend Integration & Claude SDK Setup](./phase_02_backend_integration.md)
**Focus:** Python backend with Claude Agent SDK
- HTTP streaming client setup
- Structured outputs with JSON Schema
- Safety hooks implementation
- Custom MCP tools
- System prompt management

### [Phase 3: Domain Layer - Core Entities](./phase_03_domain_layer.md)
**Focus:** Business logic and domain models
- Child profile entities (interests, skills, relationships)
- Conversation entities
- Microskill entities
- Use case definitions

### [Phase 4: Data Layer - Repositories](./phase_04_data_layer.md)
**Focus:** Data persistence and synchronization
- Repository implementations
- Local and remote data sources
- Caching strategies
- PII redaction

### [Phase 5: Claude Agent Orchestration](./phase_05_agent_orchestration.md)
**Focus:** Core AI intelligence
- Orchestrator agent with structured outputs
- Module router subagent
- Skill injector subagent
- Assessment subagent (async)
- Safety monitor with hooks
- Custom tool implementations

### [Phase 6: Presentation Layer - UI](./phase_06_presentation_layer.md)
**Focus:** Flutter UI and state management
- Conversation feature (bloc + UI)
- Streaming message display
- Child profile screens
- Parent dashboard

### [Phase 7: Advanced Features](./phase_07_advanced_features.md)
**Focus:** Production-ready enhancements
- Memory management and summarization
- Tone modulation (time-of-day, age)
- Boredom detection
- Cost tracking and monitoring
- Plugin system

### [Phase 8: Testing & Quality](./phase_08_testing.md)
**Focus:** Comprehensive testing
- Unit tests (use cases, repositories, blocs)
- Integration tests (conversation flows)
- Widget tests (UI components)
- Safety scenario testing

### [Phase 9: Safety & Privacy](./phase_09_safety_privacy.md)
**Focus:** Child safety and COPPA compliance
- Hook-based safety validation
- Audit logging
- Parent controls
- Data retention policies
- Compliance checks

### [Phase 10: Performance & Deployment](./phase_10_performance_deployment.md)
**Focus:** Production readiness
- Performance optimization
- Latency improvements
- Backend hosting (containerized)
- Monitoring and alerting
- CI/CD pipeline

## Supporting Documents

### [API Contracts](./api_contracts.md)
REST and WebSocket API specifications between Flutter and Python backend

### [Data Models](./data_models.md)
Comprehensive entity and schema definitions

### [Claude Skills Library](./claude_skills_library.md)
SKILL.md templates for microskills and prepared modules

### [System Prompts](./system_prompts.md)
CLAUDE.md templates and context injection patterns

### [Safety Guidelines](./safety_guidelines.md)
Content filtering rules, unsafe topic detection, redirect strategies

### [Testing Strategy](./testing_strategy.md)
Test scenarios, edge cases, safety validations

## Implementation Timeline
- **Phase 1:** ✓ Complete (Week 1)
- **Phase 2-3:** Weeks 2-3 (Backend + Domain)
- **Phase 4-5:** Weeks 4-6 (Data + Orchestration)
- **Phase 6:** Week 7 (UI)
- **Phase 7-8:** Weeks 8-9 (Advanced + Testing)
- **Phase 9-10:** Week 10-11 (Safety + Deploy)

## Success Metrics (v1)
- ✅ Average conversation depth: >6 turns per session
- ✅ Response latency: <2 seconds for first token
- ✅ Skill assessment confidence: >70% for ledger updates
- ✅ Zero unsafe content incidents in testing
- ✅ Parent satisfaction: ≥4/5

## Key Architectural Decisions
1. **Python Backend + Flutter Frontend** (not pure Dart)
2. **Structured Outputs** for all agent responses (JSON Schema)
3. **Multi-layered Safety** (PreToolUse hooks + Safety subagent)
4. **Custom MCP Tools** for app-specific operations
5. **Hybrid Storage** (local-first, remote sync)
6. **Plugin-based Skills** (modular, reusable)
7. **Character-Skill Decoupling:** Persona (engagement) is independent of Microskills (education). [Read More](./CHARACTER_ENGINE_ARCHITECTURE.md)
8. **Experience Split:** Distinct Admin Dashboard (React) for configuration and Student Experience (Flutter) for voice-first interaction.

## Quick Start for Developers
1. Read [Phase 2](./phase_02_backend_integration.md) for backend setup
2. Review [API Contracts](./api_contracts.md) for integration points
3. Check [Data Models](./data_models.md) for entity definitions
4. Follow phase order for implementation

## Notes
- All phases are interdependent but can have parallel work streams
- Safety and privacy are non-negotiable constraints throughout
- Latency target (<2s) drives many architecture choices
- Parent transparency requires comprehensive logging and cost tracking
