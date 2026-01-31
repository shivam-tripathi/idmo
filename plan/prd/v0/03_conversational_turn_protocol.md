# Execution Detail 03: Conversational Turn Protocol

## Objective
Define the "Request-Response" pipeline that ensures context is loaded and skills are tracked for every message.

## The Pipeline (Sequential Steps)

### Step 1: Input Analysis
- **v0 Input:** Text chat.
- **Future:** **STT (Speech-to-Text)** converts child's voice to text.
- **Intent Detection:** Is this a question? A fact sharing? A refusal to play?
- **Emotion Analysis:** Is the child excited, bored, or frustrated?
- **Initiator Extraction:** Identify initiator topic + vibe (spark vs. deep thread).

### Step 2: Context Loading
- Fetch `Child Model` (Interests + Skills).
- Fetch `Parent Goals`.
- Load `Session History` (Short-term memory).

### Step 2b: Route Selection (Prepared Modules)
- Choose whether to stay on the raw initiator topic or divert into the closest prepared module.
- Input: `[Initiator Topic, Vibe, Child Module Affinities, Safety Context]`.
- Output: `[Selected Module (or None), Bridge Strategy]`.

### Step 3: Prompt Orchestration
- Call the `Orchestration Agent` **once per turn**.
- Input: `[Child Text, Emotional State, Active Skills, Current Topic, Safety Context]`.
- Output (structured): `{ response_text, skill_attempted, energy_level, should_assess, safety_flags, module_id, mode }`.

> **v0 guidance:** If the router selects a module, the orchestration response should enter the module via a short bridge (micro-choice / invitation) and then proceed inside it.

### Step 4: Persona Refinement
- v0 should prefer **one-pass generation** where persona is applied inside the orchestration call.
- If a second pass is used, it must be optional and disabled when it harms latency.

### Step 5: Output Delivery
- **v0 Output:** Text.
- **Future:** **TTS (Text-to-Speech)** converts the refined response to a child-friendly voice.
- Update the `Session History` for the next turn.

### Step 6: Async Assessment (Non-Blocking)
- If `should_assess=true`, run the `Success Evaluator` asynchronously.
- Never delay the child-facing response to wait for scoring.

## Implementation Steps
1. Integration of OpenAI/Anthropic/Gemini APIs for the Orchestration Agent.
2. Return structured JSON from the orchestration call to support telemetry and assessment.
3. (Future) Integration of ElevenLabs or similar for high-quality, expressive child-appropriate voices.
4. (Optional) Development of the "Persona Filter" as a system prompt wrapper.

## Out of Scope (v0) / Future Work
- Voice UX (STT/TTS), barge-in, and real-time interruption handling.
- Multi-agent pipelines that require >1 blocking model call per turn.
- Large-scale authored module tooling and content ops workflows.
