# Execution Detail 04: Assessment Heuristics (Invisible Testing)

## Objective
Measure skill progression without the child realizing they are being evaluated.

## Assessment Logic
The system evaluates the child's response *immediately after* a skill-injected prompt.

### 1. Response Categorization
- **Refusal:** Child ignores the prompt or says "I don't know." (Score: 0)
- **Scaffolded Success:** Child answers but needs a hint. (Score: 1)
- **Independent Success:** Child answers correctly and explains why. (Score: 2)
- **Spontaneous Application:** Child uses the skill *without* being prompted (e.g., "Wait, if that's true, then maybe..."). (Score: 3)

> **v0 addition:** Include an **Uncertain** state when the system cannot reliably judge success (e.g., ambiguous responses, speech disfluency, topic drift).
> Uncertain turns should not reduce proficiency and should not count toward promotion.

### 2. Proficiency Scoring
- **L1 (Recognition):** Can identify the concept when named.
- **L2 (Production):** Can produce the move when prompted.
- **L3 (Transfer):** Uses the move in a different topic (e.g., from Dinosaurs to Space).
- **L4 (Generalization):** Uses the move consistently across sessions.

### 3. Data Flow
1. After Step 3 of the Turn Protocol, the `Success Evaluator` runs.
2. It compares the `Child's Response` against the `Skill Attempted`.
3. It updates the `Skill Ledger` in the `Child Model`.
4. If a threshold of 5 "Independent Successes" is met, the system flags the skill for "Promotion" to the parent.

## Confidence + Update Rules (v0)
- The evaluator returns `{ label, score, confidence }`.
- Only update the skill ledger when `confidence` is above a threshold.
- Never penalize the child for short answers alone; treat short answers as a possible engagement signal, not a failure signal.

## Implementation Steps
1. Create a "Success Classifier" prompt for the LLM.
2. Build the logic to update the database with proficiency scores.
3. Design the "Skill Promotion" notification system for the parent dashboard.

## Out of Scope (v0) / Future Work
- Calibrated evaluation with gold datasets and inter-rater agreement.
- Multimodal assessment (prosody, timing, excitement) once voice is added.
- Parent-facing evidence packs (clips, transcripts) with strong privacy controls.
