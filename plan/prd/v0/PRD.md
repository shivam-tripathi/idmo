# PRD: Interest-Driven Microskill Orchestration (IDMO) Engine (v0)

## 1. Problem Statement
Most educational apps feel like "work" because they force-feed a curriculum. Conversely, most entertainment apps are "junk" because they provide passive engagement. Parents want their kids to learn, but kids just want to play.

## 2. The Solution: IDMO Engine
The IDMO Engine is the "Trojan Horse" of the system. It takes a child's spontaneous interest (e.g., "Why do dragons breathe fire?") and dynamically maps it to a parent's developmental goal (e.g., "Causal Reasoning") without the child ever noticing a "lesson" has started.

> **v0 reality:** A child's "interest" is often a *spark* (1–2 turns), not a stable topic.
> v0 treats child input as a **conversation initiator**, then (when needed) routes into a nearby **prepared** conversation module where we can reliably sustain engagement and apply a microskill.

## 3. Core Objectives (v0)
1. **Dynamic Mapping:** Successfully bridge any child-provided topic to at least one of three active microskills.
2. **Invisible Coaching:** Maintain a "friend" persona while executing "coaching" prompts.
3. **Longitudinal Memory:** Remember the "interest state" across sessions to build a sense of a shared history.
4. **Assessment without Tests:** Rate skill proficiency based on the child's natural conversational responses.

> **Clarification (v0):** "Dynamic Mapping" means we *attempt* to map to an active microskill when it is natural and safe.
> If the topic is unsafe, too ambiguous, or the child is disengaged, the system must fall back to pure playful conversation or a gentle redirect.

## 4. Key Components
- **Initiator Extractor:** Identifies the core initiator (topic + vibe) from child input.
- **Conversation Router:** Selects the closest "prepared" module (story/game/mystery) that preserves momentum and is safe.
- **Prepared Module Library:** Curated conversation modules with known safe content, branches, and skill hooks.
- **Skill Injector:** Selects the most natural "cognitive move" from the active skill list to apply inside the selected module.
- **Tone Modulator:** Adjusts the energy/vocabulary based on time-of-day and child developmental stage.
- **Success Evaluator:** Analyzes child's reaction to coaching prompts to update the skill model.

## 5. Success Metrics
- **Engagement Depth:** Average number of turns per curiosity-driven session (> 6 turns).
- **Skill Transfer (operational):** Within 14 days, at least 2 observed instances where the child uses a target skill on a new topic without prompting, with the system assigning a high-confidence "Spontaneous Application" label.
- **Parent Satisfaction (v0 proxy):** Parent-rated value score (e.g., 1–5) after 3 sessions; target >= 4 average.

## 6. Constraints
- Must run with low latency (Conversational speed < 2s).
- Must adhere to strict safety/filtering for child-appropriate content.
- Must avoid "Lecturer Mode" — no more than 2 sentences of information per turn.

## 7. Target User + Assumptions (v0)
- **Primary user:** Child.
- **Secondary user:** Parent/caregiver.
- **Assumed age band (v0):** 6–10 years old.
	- The system should prefer simple vocabulary, short turns, and optional multiple-choice scaffolds.
	- If the child appears younger/older, the Tone Modulator can adapt, but v0 evaluation focuses on this band.

## 8. v0 Scope (What We Will Build)
- **Text-first loop:** v0 is optimized for text chat reliability and iteration speed.
- **Single-pass orchestration:** One primary model call produces both the response text and structured metadata (skill attempted, energy level, whether an assessment should run).
- **Non-blocking assessment:** Success evaluation should run asynchronously when possible and must never delay the child-facing response.
- **Memory (minimal + safe):** Store compact “interest hooks” and recent skill attempts; avoid storing raw transcripts by default.
- **Routing into prepared modules:** When an initiator is too thin, too weird, or likely to dead-end, the system uses a soft divert into the closest prepared module and continues skill work there.

## 9. Safety + Privacy (v0 Requirements)
- **Data minimization:** Store only what is needed to improve experience (interests, coarse skill stats, a few “shared memory” summaries).
- **Retention:** Raw conversational content should not be retained by default; summaries should have a short TTL unless explicitly opted in by the parent.
- **PII handling:** Child names, addresses, school names, phone numbers, etc. must be redacted from stored memory.
- **Safety fallback:** If content is unsafe or uncertain, respond with a safe redirect and mark the turn as non-assessable.

## 10. Out of Scope (v0) / Future Work
- **Voice pipeline:** STT/TTS integration, expressive voices, and real-time interruption handling.
- **Full parent dashboard:** Skill “promotion” UX, longitudinal charts, curriculum planning, and deep controls.
- **Rich longitudinal memory:** Full interest graph queries, "inside jokes" persistence beyond short TTL, and cross-device continuity at scale.
- **Advanced assessment:** Multi-model classifiers, calibrated confidence scoring across many skills, and robust transfer measurement experiments.
- **Personalization at scale:** Automated age inference, neurodiversity-aware interaction modes, multilingual support.
- **Offline mode / on-device inference** for latency and privacy.

## 11. Risks & Mitigations (v0)
- **Latency risk:** Multiple sequential model calls will exceed 2s.
	- *Mitigation:* single-call orchestration + async evaluator.
- **Noisy skill scoring:** Open-ended kid speech is hard to classify reliably.
	- *Mitigation:* add an "Unknown/Uncertain" bucket; only update skill ledger on high confidence.
- **Over-coaching (breaks magic):** Too frequent injection causes "lecturer mode".
	- *Mitigation:* strict novelty/fatigue checks + explicit entertainment fallback.
- **Initiator dead-ends:** Many child prompts are one-shot and can lead to boredom quickly.
	- *Mitigation:* treat input as initiator; route into prepared modules that sustain play while preserving the child's vibe.
