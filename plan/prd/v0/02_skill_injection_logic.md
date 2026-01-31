# Execution Detail 02: Skill Injection Logic

## Objective
The engine must decide *how* and *when* to nudge the child towards a microskill without breaking the flow of interest.

> **v0 addition:** The engine must also decide *whether the current child topic should remain the substrate*.
> If the initiator interest is likely to dead-end, the system should softly divert into the closest prepared module and do skill work there.

## The "Pivot" Framework
On every turn, the system evaluates the `Topic` vs `Active Skill`.

### 1. The Opening (Child Lead)
- Child: "Did you know a T-Rex could eat a human in one bite?"
- System identifies: Topic = Dinosaurs, Emotional State = Excitement.

### 2. The Bridge (Affirmation)
- System: "Whoa, that's terrifying! Imagine how much food they'd need for dinner every night."
- System validates the child's excitement first.

### 3. The Nudge (Skill Injection)
- **Active Skill:** Causal Reasoning.
- **System Prompt:** "If they ate everything in one bite, do you think they would run out of food really fast, or would they just get super sleepy?"
- **The Move:** Forcing the child to simulate a consequence (prediction).

## Injection Heuristics
- **Fatigue Check (v0):** If signals indicate disengagement (very short replies, repeated "no", long pauses, topic refusal), reduce injection frequency and switch to pure entertainment or offer a simpler choice-based prompt.
- **Initiator Depth Check (v0):** If the child’s initiator is one-shot ("cool fact", single question answered) or too thin to sustain 6+ turns, route into a prepared module that preserves the same vibe.
- **Novelty Check:** Do not use the same "type" of prompt (e.g., "What if?") more than twice in 10 minutes.
- **Success Scaling:** If the child fails a "Level 3" skill prompt, the next prompt in the same session must be a "Level 1" (recognition).

## Safe Fallbacks (v0)
- If the topic is unsafe/uncertain: acknowledge + redirect to a safe adjacent topic or activity.
- If the child is bored: switch modes (story, game, silly Q&A) without attempting assessment.

## Prepared Module Library (v0)
Prepared modules are curated "playgrounds" that are:
- **Engaging by default** (story/game/mystery loop)
- **Safe** (bounded content)
- **Skill-ready** (have built-in prompts for the active microskills)

Examples: "Alien Lab", "Mystery Box", "Build-a-Creature", "Two-Choice Adventure", "Silly Courtroom".

## Diversion Pattern (v0)
When routing into a prepared module, use a continuity-preserving bridge:
1. **Reflect the initiator** ("That’s awesome / spooky / hilarious")
2. **Offer a micro-choice** ("Want to do a quick experiment game or a tiny story?")
3. **Enter the module** and continue inside it.

## Implementation Steps
1. Create a "Prompt Template Library" for each microskill in the taxonomy.
2. Build the `Orchestration Agent` logic that selects a template based on the current `Child Model`.
3. Add a "Boredom Monitor" to the conversation loop to trigger a topic switch if engagement drops.

## Out of Scope (v0) / Future Work
- Personalized prompt-type avoidance learned from long-term behavior (beyond heuristics).
- Multi-objective optimization (engagement vs. skill growth vs. parental goals) with bandits/RL.
- Automatic generation of new prepared modules from open web content.
