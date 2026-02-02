# Character Flows Audit & Improvement Recommendations

## Executive Summary

This audit examines the character selection and management flows across the Flutter app and FastAPI backend. The system allows children to select AI companions (characters) for conversations, but several critical gaps prevent proper persistence and user experience.

---

## Current Architecture

### Flow Overview
1. **Character Loading**: App loads characters from `/api/v1/admin/characters`
2. **Character Selection**: User selects a character → validates existence → navigates to chat
3. **Character Usage**: Character ID passed to WebSocket conversation

### Components
- **Backend**: `CharacterService` (CRUD operations), MongoDB persistence
- **Frontend**: CharacterBloc (state management), CharacterRepository (data layer)
- **Data Flow**: RemoteDataSource → Repository → UseCase → Bloc → UI

---

## Critical Issues Found

### 🔴 **CRITICAL: Character Selection Not Persisted**

**Issue**: When a user selects a character, the selection is validated but never saved to the child profile.

**Location**: 
- `app/lib/features/characters/domain/usecases/select_character.dart` (line 20 comment says "BLoC will handle updating profile" but it doesn't)
- `app/lib/features/characters/presentation/bloc/character_bloc.dart` (line 111 only sets local state)

**Impact**: 
- Selected character is lost on app restart
- No way to show "last selected character" 
- Profile doesn't track character preferences

**Evidence**:
```dart
// select_character.dart line 20
// Character is valid and active
// The BLoC will handle updating the profile and emitting the selected state
return const Right(true);
```
But the BLoC never calls a profile update endpoint.

**Recommendation**: 
- Add `UpdateProfileCharacter` use case
- Call profile API endpoint `PUT /api/v1/profile/{child_id}` with `selected_character_id`
- Update backend profile schema to include `selected_character_id` field

---

### 🔴 **CRITICAL: Wrong API Endpoint Used**

**Issue**: App uses admin endpoint `/api/v1/admin/characters` for student-facing character selection.

**Location**: `app/lib/core/api/api_constants.dart` line 33

**Impact**:
- Security concern: Students shouldn't access admin endpoints
- Future admin-only features could break student app
- Violates separation of concerns

**Recommendation**:
- Create `/api/v1/characters` endpoint (student-facing)
- Keep `/api/v1/admin/characters` for admin operations
- Filter characters by `is_active=True` and optionally by age band

---

### 🟡 **MEDIUM: Cache TTL Not Implemented**

**Issue**: Repository defines `cacheTTL = Duration(minutes: 30)` but never checks it.

**Location**: `app/lib/features/characters/data/repositories/character_repository_impl.dart` line 17

**Impact**:
- Cache never expires, users see stale data
- No way to force refresh without manual refresh event
- Cache validity check exists but isn't used

**Evidence**:
```dart
static const Duration cacheTTL = Duration(minutes: 30);
// But getAllCharacters() doesn't check cache validity before using cache
```

**Recommendation**:
- Use `isCacheValid()` before returning cached data
- Implement cache-first strategy: check validity → use cache if valid → fetch remote if invalid/expired

---

### 🟡 **MEDIUM: Missing Age Band Filtering**

**Issue**: Characters have `ageBandMin` and `ageBandMax` but aren't filtered by child's age.

**Location**: 
- Character entity has age bands
- No filtering logic in repository or service

**Impact**:
- 6-year-old might see character for 9-11 age band
- Poor user experience, irrelevant characters shown

**Recommendation**:
- Add age filtering in `CharacterService.get_all()` or repository
- Pass child age to character fetch endpoint
- Filter: `child_age >= ageBandMin && child_age <= ageBandMax`

---

### 🟡 **MEDIUM: No Character Preference Persistence**

**Issue**: Backend profile schema doesn't include `selected_character_id` field.

**Location**: `backend/app/schemas/structured_outputs.py` - `ChildProfile` model

**Impact**:
- Cannot persist character selection
- Cannot show "last used character" on app restart
- No analytics on character preferences

**Recommendation**:
- Add `selected_character_id: Optional[str]` to `ChildProfile` schema
- Add `selected_character_id` to MongoDB child document
- Update profile endpoint to accept character selection

---

### 🟢 **LOW: Error Handling Could Be Improved**

**Issues**:
1. Character selection throws exception if character not in list (line 108)
2. No retry logic for network failures
3. Error messages are generic

**Locations**:
- `character_bloc.dart` line 108: `orElse: () => throw Exception(...)`
- No retry mechanism in repository

**Recommendation**:
- Return `Left(Failure)` instead of throwing
- Add retry logic with exponential backoff
- Provide specific error messages (e.g., "Character Sparky is no longer available")

---

### 🟢 **LOW: Mock Data Duplication**

**Issue**: Mock characters defined in both backend service and Flutter page.

**Locations**:
- `backend/app/services/character_service.py` lines 15-48
- `app/lib/features/characters/presentation/pages/character_selection_page.dart` lines 15-55

**Impact**:
- Data inconsistency risk
- Maintenance burden (update in two places)

**Recommendation**:
- Remove mock data from Flutter page
- Rely on backend fallback or proper error handling

---

## Recommended Improvements

### Priority 1: Fix Character Selection Persistence

**Backend Changes**:
1. Add `selected_character_id` to `ChildProfile` schema
2. Add endpoint: `PUT /api/v1/profile/{child_id}/character` 
3. Update `PersistenceService` to save character selection

**Frontend Changes**:
1. Create `UpdateProfileCharacter` use case
2. Update `CharacterBloc._onSelectCharacter()` to call profile update
3. Handle profile update failures gracefully

### Priority 2: Create Student-Facing Character Endpoint

**Backend Changes**:
1. Create `/api/v1/characters` endpoint
2. Filter by `is_active=True`
3. Optionally filter by age band if `child_age` query param provided
4. Return only necessary fields (no admin metadata)

### Priority 3: Implement Cache TTL

**Frontend Changes**:
1. Check `isCacheValid()` before using cache
2. Implement proper cache-first strategy
3. Add cache invalidation on character selection

### Priority 4: Add Age Band Filtering

**Backend Changes**:
1. Add optional `child_age` query param to character endpoint
2. Filter characters: `ageBandMin <= child_age <= ageBandMax`

**Frontend Changes**:
1. Pass child age when fetching characters
2. Show age-appropriate characters only

---

## Flow Diagrams

### Current Flow (Broken)
```
User Selects Character
  ↓
Validate Character Exists
  ↓
Set Local State Only ❌ (Not Persisted)
  ↓
Navigate to Chat
```

### Recommended Flow
```
User Selects Character
  ↓
Validate Character Exists
  ↓
Update Profile with selected_character_id ✅
  ↓
Set Local State
  ↓
Navigate to Chat
  ↓
On App Restart: Load Profile → Show Last Selected Character
```

---

## Testing Recommendations

1. **Unit Tests**:
   - Test character selection persists to profile
   - Test cache TTL expiration logic
   - Test age band filtering

2. **Integration Tests**:
   - Test full character selection flow
   - Test offline cache behavior
   - Test profile update on character selection

3. **E2E Tests**:
   - Select character → restart app → verify character still selected
   - Test age filtering shows correct characters
   - Test error scenarios (character deleted, network failure)

---

## Migration Notes

If implementing these changes:

1. **Database Migration**: Add `selected_character_id` field to existing child documents (nullable)
2. **API Versioning**: Consider versioning if changing existing endpoints
3. **Backward Compatibility**: Ensure app works with old backend (graceful degradation)

---

## Summary

The character flow has a solid foundation but critical gaps prevent proper persistence and user experience. The most urgent fix is persisting character selection to the profile. Secondary priorities include proper API separation, cache management, and age-based filtering.

**Estimated Effort**:
- Priority 1: 4-6 hours
- Priority 2: 2-3 hours  
- Priority 3: 2-3 hours
- Priority 4: 3-4 hours

**Total**: ~12-16 hours for all improvements
