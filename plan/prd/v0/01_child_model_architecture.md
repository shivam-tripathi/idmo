# Execution Detail 01: Child Model Architecture

## Objective
Create a persistent, evolving profile of the child that informs every conversational turn.

> **v0 principle:** Store the smallest useful state to personalize safely.
> Prefer summaries and counters over raw transcripts.

## Data Schema
Each child profile must contain:

### 1. Interest Graph
- `core_obsessions`: High-level topics (e.g., "Space", "Dinosaurs").
- `current_hooks`: Specific recent questions or facts mentioned (e.g., "The rings of Saturn").
- `entry_points`: Activities the child prefers (e.g., "Storytelling", "Quizzing the AI").

> **Note:** Interests can be fleeting. v0 should track not only topics but also which **prepared module types** reliably hold attention.

### 1b. Module Affinities (v0)
- `favorite_modules`: e.g., "Mystery", "Build-a-Creature", "Two-Choice Adventure".
- `module_success_history`: last N module choices + coarse engagement outcome.

### 2. Skill Ledger (Active Max 3)
- `skill_id`: reference to the microskill taxonomy.
- `proficiency_level`: 1-5 (from 'Recognition' to 'Generalization').
- `recent_attempts`: Log of last 5 times this skill was prompted.
- `success_rate`: Percentage of "Independent Production" vs "Scaffolded Production".

### 3. Relationship History
- `nicknames`: How the child refers to the AI and vice versa.
- `shared_memories`: List of "Inside jokes" or major topics discussed in the last 7 days.
- `energy_preference`: Morning vs. Afternoon baseline interaction style.

### 4. Safety + Privacy Fields (v0)
- `memory_opt_in`: Parent-controlled flag for whether any long-term memory is stored.
- `retention_policy`: TTL settings for summaries (e.g., 7/30/90 days).
- `pii_redaction_version`: Versioned redaction rules used for stored summaries.

## Data Handling Rules (v0)
- **Do not store raw transcripts by default.**
- **Summarize with redaction:** Names, locations, school identifiers, phone numbers, etc. must not be persisted.
- **Memory must be reversible:** Parent can clear memory; clearing removes summaries and derived memories.

## Implementation Steps
1. Define the PostgreSQL/NoSQL schema for these entities.
2. Implement a `get_child_context` function in the backend to fetch this data before every LLM call.
3. Implement a "Memory Buffer" that summarizes the last 3 sessions to keep the LLM context window lean.
4. Add a redaction pass for any persisted summary content.

## Out of Scope (v0) / Future Work
- Full interest-graph traversal and recommendations.
- Rich "inside jokes" persistence beyond short TTL.
- Cross-device syncing and multi-child household management.
- Automated discovery/generation of new prepared modules.
