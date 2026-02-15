# Learning Tracks API Reference

## Admin Endpoints

### Create Track
```http
POST /api/v1/admin/tracks
Authorization: Bearer {admin_token}
Content-Type: application/json

{
  "slug": "track-slug",
  "title": "Track Title",
  "description": "Full description",
  "subject": "math",
  "board": "CBSE",
  "grade_level": "Class 4",
  "age_range": [8, 10],
  "objectives": [
    {
      "objective_id": "obj-01",
      "title": "Objective Title",
      "concept": "Core concept description",
      "order": 1,
      "prerequisites": [],
      "assessment_criteria": "How to assess mastery",
      "difficulty": 2,
      "estimated_turns": 10,
      "hints": ["Hint 1", "Hint 2"],
      "tags": ["tag1", "tag2"]
    }
  ],
  "estimated_hours": 3.5,
  "tags": ["math", "fractions"]
}
```

**Response**: `LearningTrack` object with generated `track_id`

### List All Tracks (Admin)
```http
GET /api/v1/admin/tracks?include_inactive=false
Authorization: Bearer {admin_token}
```

**Response**: `LearningTrack[]`

### Get Track Detail (Admin)
```http
GET /api/v1/admin/tracks/{track_id}
Authorization: Bearer {admin_token}
```

**Response**: `LearningTrack` object

### Update Track
```http
PUT /api/v1/admin/tracks/{track_id}
Authorization: Bearer {admin_token}
Content-Type: application/json

{
  "title": "Updated Title",
  "objectives": [...]
}
```

**Response**: Updated `LearningTrack`

### Delete Track (Soft Delete)
```http
DELETE /api/v1/admin/tracks/{track_id}
Authorization: Bearer {admin_token}
```

**Response**: `{"success": true, "message": "Track deleted successfully"}`

---

## Parent Endpoints

### Browse Active Tracks
```http
GET /api/v1/tracks?subject=math&board=CBSE&age=8
Authorization: Bearer {parent_token}
```

**Query Parameters**:
- `subject` (optional): Filter by subject (math, english, hindi, science, etc.)
- `board` (optional): Filter by educational board (CBSE, ICSE, State)
- `age` (optional): Filter by child age (shows tracks in age range)

**Response**: `LearningTrack[]`

### Get Track Detail
```http
GET /api/v1/tracks/{track_id}
Authorization: Bearer {parent_token}
```

**Response**: `LearningTrack` with full objectives list

### Assign Track to Child
```http
POST /api/v1/children/{child_id}/tracks
Authorization: Bearer {parent_token}
Content-Type: application/json

{
  "track_id": "track-uuid-here"
}
```

**Response**: `TrackAssignment` object

**Errors**:
- `400`: Track already assigned to child
- `404`: Track not found

### List Child's Track Assignments
```http
GET /api/v1/children/{child_id}/tracks?status=active
Authorization: Bearer {parent_token}
```

**Query Parameters**:
- `status` (optional): Filter by status (active, paused, completed, abandoned)

**Response**: `AssignmentWithProgress[]`
```json
[
  {
    "assignment": {
      "assignment_id": "...",
      "child_id": "...",
      "track_id": "...",
      "status": "active",
      "current_objective_id": "obj-03",
      "objective_progress": [...],
      "started_at": "2025-02-15T10:00:00Z",
      "updated_at": "2025-02-15T12:30:00Z"
    },
    "track": {
      "track_id": "...",
      "title": "Fractions — Class 4",
      "objectives": [...]
    },
    "progress_summary": {
      "objectives_total": 6,
      "objectives_completed": 2,
      "objectives_mastered": 2,
      "completion_percentage": 33.3
    }
  }
]
```

### Get Assignment Progress Detail
```http
GET /api/v1/children/{child_id}/tracks/{assignment_id}
Authorization: Bearer {parent_token}
```

**Response**: `AssignmentWithProgress` with detailed objective progress

### Update Assignment Status
```http
PATCH /api/v1/children/{child_id}/tracks/{assignment_id}
Authorization: Bearer {parent_token}
Content-Type: application/json

{
  "status": "paused"
}
```

**Allowed Status Values**:
- `active`: Resume a paused assignment
- `paused`: Temporarily pause the assignment
- `abandoned`: Give up on the assignment

**Response**: Updated `TrackAssignment`

### Abandon Assignment
```http
DELETE /api/v1/children/{child_id}/tracks/{assignment_id}
Authorization: Bearer {parent_token}
```

**Response**: `{"success": true, "message": "Track assignment abandoned"}`

---

## Data Models

### LearningTrack
```typescript
{
  track_id: string;
  slug: string;
  title: string;
  description: string;
  subject: string;  // "math", "english", "hindi", "science", etc.
  board: string | null;  // "CBSE", "ICSE", "State", null for universal
  grade_level: string | null;  // "Class 4", "Age 7-8"
  age_range: [number, number];  // [min_age, max_age]
  objectives: LearningObjective[];
  total_objectives: number;
  estimated_hours: number;
  tags: string[];
  is_active: boolean;
  created_by: string;  // "system" or parent_id
  created_at: string;  // ISO datetime
  updated_at: string;
}
```

### LearningObjective
```typescript
{
  objective_id: string;
  title: string;
  concept: string;
  order: number;  // 1-based position
  prerequisites: string[];  // objective_ids
  assessment_criteria: string;
  difficulty: number;  // 1-5
  estimated_turns: number;
  hints: string[];  // max 3
  tags: string[];
}
```

### TrackAssignment
```typescript
{
  assignment_id: string;
  child_id: string;
  track_id: string;
  assigned_by: string;  // parent_id
  status: "active" | "paused" | "completed" | "abandoned";
  current_objective_id: string | null;
  objective_progress: ObjectiveProgress[];
  started_at: string;
  paused_at: string | null;
  completed_at: string | null;
  updated_at: string;
}
```

### ObjectiveProgress
```typescript
{
  objective_id: string;
  status: "not_started" | "in_progress" | "practiced" | "mastered";
  attempts: number;
  correct_attempts: number;
  last_attempted_at: string | null;
  mastered_at: string | null;
  notes: string[];
}
```

### AssignmentWithProgress
```typescript
{
  assignment: TrackAssignment;
  track: LearningTrack;
  progress_summary: {
    objectives_total: number;
    objectives_completed: number;  // practiced or mastered
    objectives_mastered: number;
    completion_percentage: number;  // 0-100
  };
}
```

---

## Mastery Logic

**Objective Mastery Threshold**:
- 3 consecutive correct attempts **OR**
- 5 total correct attempts

**Status Progression**:
1. `not_started` → first attempt
2. `in_progress` → ongoing attempts
3. `mastered` → threshold met
4. Auto-advance to next objective

**Assignment Completion**:
- When all objectives reach `mastered` status
- `status` → `completed`
- `completed_at` timestamp set
- Removed from child's `active_track_ids`

---

## Example Usage Flow

### 1. Parent Browses Tracks
```bash
curl -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8000/api/v1/tracks?subject=math&age=8"
```

### 2. Parent Views Track Details
```bash
curl -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8000/api/v1/tracks/$TRACK_ID"
```

### 3. Parent Assigns Track to Child
```bash
curl -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"track_id": "'$TRACK_ID'"}' \
  "http://localhost:8000/api/v1/children/$CHILD_ID/tracks"
```

### 4. Child Has Conversation
WebSocket conversation includes academic assessment in agent response:
```json
{
  "type": "complete",
  "response": {
    "response_text": "Great job! 1/2 is the same as 2/4!",
    "academic_assessment": {
      "track_id": "...",
      "objective_id": "frac-equiv-03",
      "is_correct": true,
      "confidence": 0.9,
      "evidence": "Child correctly identified equivalent fractions",
      "misconception": null
    }
  }
}
```

### 5. Parent Checks Progress
```bash
curl -H "Authorization: Bearer $TOKEN" \
  "http://localhost:8000/api/v1/children/$CHILD_ID/tracks/$ASSIGNMENT_ID"
```

Response shows updated `correct_attempts` and status progression.

---

## Authentication

All endpoints require JWT authentication via Bearer token:
```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Admin endpoints** require `is_admin: true` in parent profile.

**Parent endpoints** verify:
1. Valid JWT token
2. Child belongs to authenticated parent (`child_id` in `parent.child_ids`)

---

## Error Responses

```json
{
  "detail": "Error message"
}
```

**Common HTTP Status Codes**:
- `400`: Bad request (validation error, track already assigned)
- `401`: Unauthorized (missing/invalid token)
- `403`: Forbidden (not admin, child not owned by parent)
- `404`: Not found (track, assignment, child not found)
- `503`: Service unavailable (MongoDB not configured)
