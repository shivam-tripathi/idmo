# Phase 4: Data Layer Implementation Plan

## Overview
Implement the data layer to connect Flutter domain entities with the backend API and local storage.

## Objectives
1. Create data models (DTOs) for JSON serialization/deserialization
2. Build remote data sources (API client + WebSocket)
3. Implement local data sources (caching)
4. Create repository implementations
5. Set up dependency injection
6. Add error handling and mapping

## Architecture

```
Domain Layer (Phase 3 ✅)
    ↓ (depends on)
Data Layer (Phase 4 🔄)
├── Models (DTOs)
│   ├── Serialize domain → JSON
│   └── Deserialize JSON → domain
├── Data Sources
│   ├── Remote (API + WebSocket)
│   └── Local (SharedPreferences + Hive)
└── Repository Implementations
    └── Map between models and entities
```

## Task Breakdown

### 4.1 Data Models (DTOs) - 2-3 hours
Create models that can serialize/deserialize JSON.

**Conversation Feature:**
- `MessageModel` - extends Message entity
- `ConversationModel` - extends Conversation entity
- `AgentResponseModel` - extends AgentResponse entity

**Profile Feature:**
- `ChildProfileModel` - extends ChildProfile entity
- `SkillLedgerEntryModel` - extends SkillLedgerEntry

**Skills Feature:**
- `MicroSkillModel` - extends MicroSkill
- `SkillAttemptRecordModel` - extends SkillAttemptRecord

Each model needs:
- `fromJson(Map<String, dynamic>)` factory constructor
- `toJson()` method
- `toDomain()` method (convert to entity)
- `fromDomain()` factory constructor (convert from entity)

### 4.2 Remote Data Sources - 3-4 hours

**ConversationRemoteDataSource:**
- REST API calls with Dio
- WebSocket streaming for conversations
- Error handling and retries

**ProfileRemoteDataSource:**
- CRUD operations for profiles
- Skill ledger updates
- Interest management

**SkillRemoteDataSource:**
- Load skill library
- Record skill attempts
- Get attempt history

**Setup:**
- Base API client configuration
- Interceptors (logging, auth, error handling)
- WebSocket connection manager
- Automatic reconnection logic

### 4.3 Local Data Sources - 2-3 hours

**ConversationLocalDataSource:**
- Cache conversation history
- Store last N messages
- Session metadata

**ProfileLocalDataSource:**
- Cache child profile
- Store offline changes
- Sync queue management

**SkillLocalDataSource:**
- Cache skill library
- Store attempt records
- Offline support

**Storage Strategy:**
- SharedPreferences: Simple key-value (settings, flags)
- Hive: Structured data (conversations, profiles, skills)
- Local-first approach with sync

### 4.4 Repository Implementations - 3-4 hours

**ConversationRepositoryImpl:**
- Combine remote + local data sources
- Implement caching strategy
- Handle offline mode
- Stream management

**ProfileRepositoryImpl:**
- Local-first strategy
- Background sync
- Conflict resolution

**SkillRepositoryImpl:**
- Cache skill library locally
- Sync attempt records

**Error Mapping:**
- Map exceptions to domain Failures
- Network errors → NetworkFailure
- Cache errors → CacheFailure
- API errors → ServerFailure

### 4.5 Dependency Injection - 1 hour

Update `injection_container.dart`:
- Register data sources
- Register repositories
- Register API clients
- Register use cases

### 4.6 Testing - 2 hours (optional)

- Unit tests for models (JSON serialization)
- Unit tests for data sources (mocked API)
- Unit tests for repositories (mocked data sources)

## Dependencies to Add

```yaml
# pubspec.yaml additions
dependencies:
  # HTTP client
  dio: ^5.4.0
  
  # WebSocket
  web_socket_channel: ^2.4.0
  
  # Local storage
  shared_preferences: ^2.2.2
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  path_provider: ^2.1.2
  
  # JSON serialization
  json_annotation: ^4.8.1

dev_dependencies:
  # Code generation
  build_runner: ^2.4.7
  json_serializable: ^6.7.1
  hive_generator: ^2.0.1
```

## Implementation Order

### Priority 1: Models + Remote API (Focus on conversation)
1. Create `MessageModel`, `AgentResponseModel`
2. Set up Dio API client
3. Implement `ConversationRemoteDataSource`
4. Implement `ConversationRepositoryImpl`
5. Test with backend API

### Priority 2: WebSocket Streaming
1. Set up WebSocket client
2. Add streaming to `ConversationRemoteDataSource`
3. Update repository to handle streams
4. Test real-time messaging

### Priority 3: Local Storage
1. Set up Hive
2. Create `ConversationLocalDataSource`
3. Add caching to repository
4. Test offline mode

### Priority 4: Profile + Skills
1. Create profile models
2. Implement profile data sources
3. Implement profile repository
4. Add skill models and data sources

## File Structure

```
lib/features/
├── conversation/
│   ├── data/
│   │   ├── models/
│   │   │   ├── message_model.dart
│   │   │   ├── conversation_model.dart
│   │   │   └── agent_response_model.dart
│   │   ├── datasources/
│   │   │   ├── conversation_remote_data_source.dart
│   │   │   └── conversation_local_data_source.dart
│   │   └── repositories/
│   │       └── conversation_repository_impl.dart
│   └── domain/ (already complete)
├── profile/
│   └── data/
│       ├── models/
│       ├── datasources/
│       └── repositories/
└── skills/
    └── data/
        ├── models/
        ├── datasources/
        └── repositories/

lib/core/
├── api/
│   ├── api_client.dart (Dio setup)
│   ├── api_constants.dart (endpoints)
│   └── websocket_client.dart
└── storage/
    └── hive_setup.dart
```

## Success Criteria

- [ ] All models can serialize/deserialize JSON correctly
- [ ] API client can make requests to backend
- [ ] WebSocket can stream messages in real-time
- [ ] Repositories implement all interface methods
- [ ] Error handling maps exceptions to Failures
- [ ] Local caching works offline
- [ ] Dependency injection is complete
- [ ] Integration test: Send message → Receive streaming response

## Estimated Time

- Models: 3 hours
- Remote data sources: 4 hours
- Local data sources: 3 hours
- Repositories: 4 hours
- DI + Testing: 2 hours
- **Total: ~16 hours (2 days)**

## Next Phase Preview

After Phase 4, we'll have:
- Complete data flow from UI → Repository → API → Backend
- Ready for Phase 5: Presentation Layer (Blocs + UI)
