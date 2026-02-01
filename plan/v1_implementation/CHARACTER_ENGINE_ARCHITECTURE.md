# Architectural Decision: Character-Skill Decoupling

## Context
Originally, the agent's persona was partially hardcoded or tightly coupled with the general system prompt. To support a more flexible "Student Experience," we needed a way to allow children to choose different companions (characters) while still receiving the specific educational coaching (skills) configured by their parents.

## Decision: Three-Layer Prompt Composition
We have moved to a modular system prompt architecture where the final instructions given to the AI (Claude) are composed of three distinct layers:

### 1. The Engine Layer (Base)
- **Responsibility:** Safety, Operational Rules, and Output Format.
- **Constraints:** Max 1-3 sentences, simple vocabulary (age 6-10), no lecturing.
- **Output:** Strict JSON structure for backend-frontend synchronization.

### 2. The Character Layer (Persona)
- **Responsibility:** Engagement, Tone, and "Who" the AI is.
- **Source:** Created and managed via the **Admin Dashboard**.
- **Examples:** Sparky (Bubbly Robot), Luna (Magical Cat), Dexter (Brave Explorer).
- **Independence:** Characters are "skill-agnostic" agents focused on the child's vibe and interest.

### 3. The Skill Layer (Educational)
- **Responsibility:** "What" the AI is coaching.
- **Source:** Configured by **Parents** for each individual child.
- **Independence:** Skills are "character-agnostic." Any character can pick up any skill (e.g., Causal Reasoning, Prediction) and weave it into the conversation.

## Implementation Details

### Backend
- **CharacterService:** Manages character definitions (Persona Prompts, Greetings, Avatars).
- **ClaudeService:** Dynamically fetches the selected `character_id` and the child's `active_skills` to build the composite system prompt on every turn.
- **WebSocket Protocol:** Updated to accept `character_id` as a connection parameter to ensure consistency.

### Frontend (Student Experience)
- **Character Selection:** Immersive UI for choosing a companion.
- **Immersive Chat:** Voice-first design focusing on character interaction rather than a text-heavy list.
- **Data Flow:** The selected `characterId` is propagated from the UI through the BLoC layer down to the WebSocket client.

## Benefits
- **Personalization:** Parents can swap skills without changing the character the child loves.
- **Scalability:** New characters can be added via the Admin UI without touching the core engine or skill logic.
- **Engagement:** High-fidelity persona-driven conversation improves session depth.
