# Next Implementation: Dependency Injection + Phase 5 Start

## Current Status
- ✅ Phase 4 Data Layer: 100% Complete
- ⏸️ Dependency Injection: Skeleton exists, needs full registration
- ⏸️ Phase 5 Presentation Layer: Not started

## Implementation Plan

### Part 1: Dependency Injection Setup (30 minutes)

#### Step 1: Register Core Dependencies
- [ ] SharedPreferences (async singleton)
- [ ] ApiClient (singleton)
- [ ] WebSocketClient (singleton)
- [ ] NetworkInfo (singleton with connectivity_plus)

#### Step 2: Register Conversation Feature
- [ ] ConversationRemoteDataSource
- [ ] ConversationLocalDataSource
- [ ] ConversationRepository
- [ ] SendMessageUseCase
- [ ] CreateSessionUseCase
- [ ] LoadHistoryUseCase

#### Step 3: Register Profile Feature
- [ ] ProfileRemoteDataSource
- [ ] ProfileLocalDataSource
- [ ] ProfileRepository
- [ ] LoadProfileUseCase
- [ ] UpdateSkillLedgerUseCase

#### Step 4: Register Skills Feature
- [ ] SkillRemoteDataSource
- [ ] SkillLocalDataSource
- [ ] SkillRepository

#### Step 5: Update Main.dart
- [ ] Call initDependencies() before runApp()
- [ ] Add error handling for DI initialization
- [ ] Remove old placeholder code

### Part 2: Phase 5 - Conversation Bloc (2 hours)

#### Step 1: Create Bloc Events & States
- [ ] ConversationEvent (sealed class with Freezed)
  - StartSession
  - SendMessage
  - LoadHistory
  - StreamResponse
- [ ] ConversationState (sealed class with Freezed)
  - Initial
  - Loading
  - SessionActive
  - Streaming
  - MessageSent
  - Error

#### Step 2: Implement ConversationBloc
- [ ] Handle StartSession event
- [ ] Handle SendMessage with streaming
- [ ] Handle LoadHistory
- [ ] Emit appropriate states
- [ ] Error handling

#### Step 3: Create Basic Chat UI
- [ ] Chat screen layout
- [ ] Message list widget
- [ ] Input field widget
- [ ] Streaming indicator
- [ ] Error display

#### Step 4: Wire Everything Together
- [ ] Provide ConversationBloc in widget tree
- [ ] Connect UI to bloc events
- [ ] Listen to bloc states
- [ ] Update UI based on states

### Part 3: Backend Integration Test (Optional - 30 minutes)
- [ ] Start backend server
- [ ] Add Anthropic API key to backend/.env
- [ ] Test health endpoint
- [ ] Test conversation session creation
- [ ] Test message sending
- [ ] Test WebSocket streaming

## Decision Points

### Should we do backend integration test first?
**Recommendation:** No, continue with DI + Presentation Layer
- Backend is already tested with test_setup.py
- Can test integration after UI is built
- More motivating to see UI working

### Which Bloc to build first?
**Recommendation:** ConversationBloc
- Core feature of the app
- Most complex (streaming)
- Once working, others will be easier

### How much UI to build?
**Recommendation:** Minimal but functional
- Simple message list
- Basic input field
- Focus on streaming functionality
- Polish UI later

## Success Criteria

### Dependency Injection
- [ ] All dependencies registered
- [ ] No runtime DI errors
- [ ] App starts successfully
- [ ] Can resolve all registered types

### Conversation Bloc
- [ ] Can create session
- [ ] Can send messages
- [ ] Streaming updates work
- [ ] States emit correctly
- [ ] Errors handled gracefully

### Basic UI
- [ ] Can type and send message
- [ ] Messages display in list
- [ ] Streaming text appears
- [ ] Error messages shown
- [ ] Loading indicators work

## Implementation Order

1. **Now:** Dependency Injection (30 min)
2. **Next:** ConversationBloc structure (30 min)
3. **Then:** ConversationBloc implementation (1 hour)
4. **Finally:** Basic Chat UI (1 hour)

**Total Estimated Time:** 3 hours

---

**Starting with Step 1: Dependency Injection**
