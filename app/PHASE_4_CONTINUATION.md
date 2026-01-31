# Phase 4 Continuation: Profile & Skills Data Layer

## Current Status
- ✅ **Conversation Feature:** Complete (models, data sources, repository)
- ✅ **Core Infrastructure:** Complete (API client, WebSocket, constants)
- ⏸️ **Profile Feature:** Domain layer only
- ⏸️ **Skills Feature:** Domain layer only

## Implementation Plan

### Part 1: Profile Feature Data Layer (Priority 1)

**Estimated Time:** 2.5 hours

#### 1.1 Profile Models (45 minutes)
- [ ] `ChildProfileModel` with JSON serialization
  - Fields: id, name, age, interests, skillLedger, relationships, activeSkills, energyHistory, createdAt, updatedAt
  - Age validation (6-10 years)
  - Max 3 active skills validation
  - Success rate calculations
- [ ] `SkillLedgerEntryModel` with JSON serialization
  - Fields: skillId, skillName, successCount, attemptCount, lastAttemptDate
  - Success rate property
- [ ] `InterestModel` for interest graph
  - Fields: topic, strength (0.0-1.0), lastMentioned
- [ ] Run code generation

#### 1.2 Profile Remote Data Source (45 minutes)
- [ ] `ProfileRemoteDataSource` abstract interface
  - `getProfile(childId)` - GET /api/v1/profile/{child_id}
  - `createProfile(profile)` - POST /api/v1/profile
  - `updateProfile(childId, profile)` - PUT /api/v1/profile/{child_id}
  - `deleteProfile(childId)` - DELETE /api/v1/profile/{child_id}
  - `updateInterests(childId, interests)` - PUT /api/v1/profile/{child_id}/interests
  - `updateSkillLedger(childId, entry)` - POST /api/v1/profile/{child_id}/skills
  - `deleteSkill(childId, skillId)` - DELETE /api/v1/profile/{child_id}/skills/{skill_id}
- [ ] `ProfileRemoteDataSourceImpl` implementation
  - Use ApiClient for all requests
  - Map responses to models
  - Proper error handling

#### 1.3 Profile Local Data Source (30 minutes)
- [ ] `ProfileLocalDataSource` abstract interface
  - `cacheProfile(profile)` - Store in SharedPreferences
  - `getCachedProfile(childId)` - Retrieve from cache
  - `clearProfile(childId)` - Remove from cache
  - `cacheInterests(childId, interests)` - Cache interest updates
  - `getLastProfileUpdate(childId)` - Track sync timestamp
- [ ] `ProfileLocalDataSourceImpl` implementation
  - JSON serialization for storage
  - Key naming convention: `profile_{childId}`

#### 1.4 Profile Repository Implementation (30 minutes)
- [ ] `ProfileRepositoryImpl` implements `ProfileRepository`
  - All 8 methods from domain interface
  - Local-first read strategy
  - Remote-first write with local cache update
  - Network connectivity checks
  - Error mapping (Exception → Failure)
- [ ] Integration points:
  - `NetworkInfo` for connectivity
  - `ProfileRemoteDataSource` for API calls
  - `ProfileLocalDataSource` for caching

### Part 2: Skills Feature Data Layer (Priority 2)

**Estimated Time:** 1.5 hours

#### 2.1 Skills Models (30 minutes)
- [ ] `MicroSkillModel` with JSON serialization
  - Fields: id, name, description, category, targetAge, difficultyLevel
  - Maps to MicroSkill domain entity
- [ ] `SkillAttemptRecordModel` with JSON serialization
  - Fields: id, skillId, timestamp, assessment, score, confidence, context
  - Maps to SkillAttemptRecord domain entity

#### 2.2 Skills Remote Data Source (30 minutes)
- [ ] `SkillRemoteDataSource` abstract interface
  - `getSkillLibrary()` - GET all available skills (future endpoint)
  - `getSkillById(skillId)` - GET specific skill details
  - `logSkillAttempt(childId, attempt)` - POST skill attempt
  - `getAttemptHistory(childId, skillId)` - GET attempt history
- [ ] `SkillRemoteDataSourceImpl` implementation
  - Note: Some endpoints may return mock data initially

#### 2.3 Skills Local Data Source (15 minutes)
- [ ] `SkillLocalDataSource` abstract interface
  - `cacheSkillLibrary(skills)` - Store available skills
  - `getCachedSkillLibrary()` - Retrieve skill library
  - `cacheAttempt(attempt)` - Store attempt locally
- [ ] `SkillLocalDataSourceImpl` implementation

#### 2.4 Skills Repository Implementation (15 minutes)
- [ ] `SkillRepositoryImpl` implements `SkillRepository`
  - All 5 methods from domain interface
  - Cache skill library locally (rarely changes)
  - Log attempts locally first, sync to remote

### Part 3: Dependency Injection (Priority 3)

**Estimated Time:** 30 minutes

#### 3.1 Update GetIt Registration
- [ ] Register core dependencies:
  - `ApiClient` (singleton)
  - `WebSocketClient` (singleton)
  - `NetworkInfo` (singleton)
  - `SharedPreferences` (async singleton)
- [ ] Register conversation dependencies:
  - `ConversationRemoteDataSource`
  - `ConversationLocalDataSource`
  - `ConversationRepository`
  - All conversation use cases
- [ ] Register profile dependencies:
  - `ProfileRemoteDataSource`
  - `ProfileLocalDataSource`
  - `ProfileRepository`
  - All profile use cases
- [ ] Register skills dependencies:
  - `SkillRemoteDataSource`
  - `SkillLocalDataSource`
  - `SkillRepository`
- [ ] Update main.dart to initialize DI

### Part 4: Testing (Priority 4)

**Estimated Time:** 1.5 hours (deferred for now)

#### 4.1 Unit Tests (Future)
- [ ] Repository tests with mocked data sources
- [ ] Data source tests with mocked API client
- [ ] Model serialization tests

#### 4.2 Integration Tests (Future)
- [ ] Full conversation flow test
- [ ] Profile CRUD operations
- [ ] Skill attempt logging

## Implementation Order

### Session 1 (Now): Profile Feature (~2.5 hours)
1. Create profile models (45 min)
2. Create profile remote data source (45 min)
3. Create profile local data source (30 min)
4. Implement profile repository (30 min)
5. Run code generation and fix errors (15 min)

### Session 2 (Next): Skills + DI (~2 hours)
1. Create skills models (30 min)
2. Create skills data sources (45 min)
3. Implement skills repository (15 min)
4. Update dependency injection (30 min)

### Session 3 (Later): Testing (~1.5 hours)
1. Write unit tests
2. Integration tests
3. Backend integration test

## Key Decisions

### Profile Storage Strategy
- **Local-first reads:** Profile rarely changes, cache aggressively
- **Remote-first writes:** Always try to sync profile updates to backend
- **Interests:** Update locally immediately, sync to remote in background
- **Skill Ledger:** Update locally, sync on next session start

### Skills Library Strategy
- **Cache entire library:** Skills are static, load once and cache
- **Attempt logging:** Local-first, batch sync to remote
- **No pagination:** Small dataset (~30-50 skills for MVP)

### Error Handling
- **Profile not found:** Create default profile
- **Network errors:** Use cached data, queue writes for retry
- **Sync conflicts:** Last-write-wins for MVP

## Success Criteria
- [ ] All profile CRUD operations working
- [ ] Profile caching functional
- [ ] Skills library loads and caches
- [ ] Skill attempts can be logged
- [ ] All dependencies registered in GetIt
- [ ] Code compiles without errors
- [ ] Flutter analyze passes (minor warnings OK)

## Next Session After This
- **Phase 5:** Presentation Layer (Blocs and UI)
- Start with ConversationBloc and chat UI
- Test full end-to-end flow with backend

---

**Ready to implement Profile feature data layer now!**
