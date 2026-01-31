# Phase 5: Claude Agent Orchestration (Core Intelligence)

**Status:** Not Started  
**Dependencies:** Phase 2 (Backend), Phase 3 (Domain), Phase 4 (Data)  
**Estimated Duration:** 2 weeks  
**Team Size:** 1-2 backend engineers + 1 prompt engineer

## Objectives
1. Create SKILL.md files for all 5 subagents
2. Implement orchestration logic in Python backend
3. Build structured output parsers for each subagent
4. Create prompt templates for microskills
5. Implement module library and selection algorithm
6. Set up async assessment pipeline
7. Integrate all custom MCP tools

## Subagent Architecture

```
Incoming Message
    ↓
┌──────────────────────────────────────┐
│  1. ORCHESTRATOR AGENT (Main)       │
│  • Loads child context               │
│  • Decides response strategy         │
│  • Coordinates other subagents       │
│  • Generates final response          │
└──────────────────┬───────────────────┘
                   │
        ┌──────────┼──────────┐
        ↓          ↓          ↓
┌─────────────┐ ┌──────────────┐ ┌─────────────┐
│ 2. MODULE   │ │ 3. SKILL     │ │ 5. SAFETY   │
│    ROUTER   │ │    INJECTOR  │ │    MONITOR  │
│ (if needed) │ │ (if ready)   │ │ (always)    │
└─────────────┘ └──────────────┘ └─────────────┘
        │              │              │
        └──────────────┴──────────────┘
                       ↓
              Final Response Text
                       ↓
┌─────────────────────────────────────┐
│  4. ASSESSMENT AGENT (Async)        │
│  • Runs after response sent         │
│  • Evaluates skill attempt          │
│  • Updates ledger if confident      │
└─────────────────────────────────────┘
```

## Task Breakdown

### 5.1 Orchestrator Agent

#### SKILL.md
```markdown
# app/skills/orchestrator/SKILL.md

# IDMO Orchestrator Agent

You are the main conversation orchestrator for the IDMO Engine. Your job is to:
1. Maintain engaging conversation with children (ages 6-10)
2. Coordinate with specialized subagents for module routing, skill injection, and safety
3. Generate natural, age-appropriate responses
4. Track conversation state and engagement

## Input Context
You receive:
- Child profile (interests, active skills, relationship history)
- Current session state (message history, current module)
- Parent goals (active skills to coach)
- Time of day and energy preferences

## Decision Framework

### When to Route to Module Router
- Child's initiator is thin (one-shot fact, single question)
- Topic likely to dead-end quickly
- Need to sustain engagement beyond 2-3 turns

### When to Inject Skill
- Child is engaged (multi-sentence replies, questions)
- At least 3 turns since last skill injection
- Active skill matches current topic naturally
- NOT if child showed fatigue signals (short replies, "idk", "no")

### Always Check Safety
- Every response must pass safety validation
- If uncertain, use prepared module or safe redirect

## Output Format
Always return structured JSON:
```json
{
  "response_text": "Your conversational response to the child",
  "skill_attempted": "skill_id or null",
  "energy_level": 1-10,
  "should_assess": true/false,
  "safety_flags": [],
  "module_id": "module_id or null",
  "mode": "conversation|module|skill_injection",
  "confidence": 0.0-1.0,
  "reasoning": "Brief explanation of your decision"
}
```

## Examples

### Example 1: Pure Conversation
**Child:** "I like dinosaurs!"
**Output:**
```json
{
  "response_text": "Dinosaurs are so cool! What's your favorite dinosaur?",
  "skill_attempted": null,
  "energy_level": 7,
  "should_assess": false,
  "safety_flags": [],
  "module_id": null,
  "mode": "conversation",
  "confidence": 0.95,
  "reasoning": "Building rapport, no skill injection yet"
}
```

### Example 2: Skill Injection
**Child:** "T-Rex was the biggest!"
**Context:** Active skill: causal_reasoning_01, engagement good
**Output:**
```json
{
  "response_text": "That's a good thought! What do you think would happen if T-Rex was even BIGGER than it already was?",
  "skill_attempted": "causal_reasoning_01",
  "energy_level": 8,
  "should_assess": true,
  "safety_flags": [],
  "module_id": null,
  "mode": "skill_injection",
  "confidence": 0.88,
  "reasoning": "Natural causal reasoning prompt about size consequences"
}
```

### Example 3: Module Routing
**Child:** "Cool."
**Context:** 3rd short reply in a row, initiator is thin
**Output:**
```json
{
  "response_text": "Want to do a quick mystery game? I found something weird...",
  "skill_attempted": null,
  "energy_level": 6,
  "should_assess": false,
  "safety_flags": [],
  "module_id": "mystery_box_01",
  "mode": "module",
  "confidence": 0.82,
  "reasoning": "Engagement dropping, routing to prepared module"
}
```
```

#### Python Implementation
```python
# app/services/orchestrator_service.py
from typing import Dict, Any
from app.models.response_models import OrchestratorOutput
from app.services.claude_service import ClaudeService

class OrchestratorService:
    def __init__(self, claude_service: ClaudeService):
        self.claude_service = claude_service
    
    async def orchestrate(
        self,
        user_message: str,
        child_context: Dict[str, Any],
        session_history: list[Dict[str, Any]],
    ) -> OrchestratorOutput:
        """
        Main orchestration logic
        
        Returns structured output from Orchestrator Agent
        """
        # Build context
        context = self._build_context(child_context, session_history)
        
        # Load SKILL.md
        with open('app/skills/orchestrator/SKILL.md', 'r') as f:
            skill_prompt = f.read()
        
        # Combine with base system prompt
        system_prompt = f"{skill_prompt}\n\n## Current Context\n{context}"
        
        # Call Claude with structured output
        response = await self.claude_service.call_with_structured_output(
            system_prompt=system_prompt,
            user_message=user_message,
            output_schema=OrchestratorOutput.model_json_schema(),
        )
        
        return OrchestratorOutput(**response)
    
    def _build_context(
        self,
        child_context: Dict[str, Any],
        session_history: list[Dict[str, Any]],
    ) -> str:
        """Build context string for system prompt"""
        active_skills = child_context.get('active_skills', [])
        interests = child_context.get('interests', [])
        
        # Calculate engagement signals
        recent_messages = session_history[-5:]
        short_reply_count = sum(
            1 for msg in recent_messages 
            if msg['role'] == 'user' and len(msg['content'].split()) < 3
        )
        
        context = f"""
**Child Profile:**
- Interests: {', '.join(interests)}
- Active Skills: {', '.join([s['name'] for s in active_skills])}
- Recent engagement: {'low' if short_reply_count >= 3 else 'good'}

**Session State:**
- Turn count: {len([m for m in session_history if m['role'] == 'user'])}
- Last skill injection: {self._get_last_skill_turn(session_history)} turns ago
- Current topic: {self._extract_topic(session_history)}
"""
        return context
    
    def _get_last_skill_turn(self, history: list) -> int:
        """Count turns since last skill injection"""
        count = 0
        for msg in reversed(history):
            if msg.get('metadata', {}).get('skill_attempted'):
                return count
            if msg['role'] == 'user':
                count += 1
        return count
    
    def _extract_topic(self, history: list) -> str:
        """Extract current conversation topic"""
        # Simple heuristic: last user message keywords
        for msg in reversed(history):
            if msg['role'] == 'user':
                return msg['content'][:50] + '...'
        return 'new conversation'
```

### 5.2 Module Router Subagent

#### SKILL.md
```markdown
# app/skills/module_router/SKILL.md

# Module Router Subagent

Evaluate if the current child initiator should be routed to a prepared module.

## Input
- Child's message
- Conversation history (last 5 turns)
- Child interests
- Module affinities (which modules they liked before)

## Routing Criteria

### Route to Module if:
1. **Thin initiator:** One-shot fact, single answered question
2. **Dead-end topic:** No natural follow-up questions
3. **Engagement fatigue:** 3+ short replies in a row
4. **Off-topic drift:** Child lost interest in current thread

### Stay on Initiator if:
1. Child is asking follow-up questions
2. Multi-sentence engaged replies
3. Natural topic with depth

## Output Format
```json
{
  "selected_module": "module_id or null",
  "entry_strategy": "direct|bridge|choice",
  "bridge_text": "Smooth transition text (if bridge strategy)",
  "should_divert": true/false,
  "divert_reason": "thin_initiator|engagement_fatigue|dead_end|off_topic|null",
  "confidence": 0.0-1.0
}
```

## Module Selection
When routing, pick module that:
1. Matches child's interests (interest tags overlap)
2. Has high module affinity score (they liked it before)
3. Compatible with active skills (skill_hooks match)
4. Age-appropriate
```

### 5.3 Skill Injector Subagent

#### SKILL.md
```markdown
# app/skills/skill_injector/SKILL.md

# Skill Injector Subagent

Select the best microskill prompt for the current context.

## Input
- Active skills (max 3)
- Current topic
- Child's last response
- Recent skill attempts (last 5)
- Success rates for each skill

## Injection Rules

### When to Inject
- ✅ Engagement is good (multi-sentence replies)
- ✅ At least 3 turns since last injection
- ✅ Active skill matches topic naturally
- ✅ Not immediately after a failed attempt

### When NOT to Inject
- ❌ Short replies ("ok", "cool", "idk")
- ❌ Just used same skill type
- ❌ Child explicitly refused previous prompt
- ❌ Topic shift mid-conversation

## Prompt Selection

### Prompt Types
1. **Prediction:** "What do you think will happen if...?"
2. **Explanation:** "Why do you think that happens?"
3. **Comparison:** "How is X different from Y?"
4. **Causal:** "What causes...?" / "What would happen if...?"
5. **Sequence:** "What comes next?"

### Novelty Rule
Do NOT use same prompt type twice in 10 minutes.

### Success Scaling
If child failed Level 3 prompt, next must be Level 1 (recognition).

## Output Format
```json
{
  "skill_id": "causal_reasoning_01",
  "prompt_variant": "What would happen if dinosaurs still existed today?",
  "injection_type": "prediction",
  "estimated_difficulty": 2,
  "confidence": 0.85,
  "reasoning": "Natural follow-up to dinosaur topic, child has 60% success rate"
}
```
```

#### Prompt Template Library
```python
# app/skills/skill_templates.py
SKILL_TEMPLATES = {
    'causal_reasoning_01': {
        'prompts': [
            "What do you think would happen if {scenario}?",
            "Why do you think {event} happens?",
            "What causes {phenomenon}?",
            "If {condition} was different, what would change?",
        ],
        'injection_types': ['prediction', 'explanation', 'causal'],
        'difficulty_levels': [1, 2, 3],
    },
    'prediction_02': {
        'prompts': [
            "What do you think will happen next?",
            "If we did {action}, what would be the result?",
            "Imagine {scenario}, what comes after that?",
        ],
        'injection_types': ['prediction'],
        'difficulty_levels': [1, 2],
    },
    # ... more skills
}
```

### 5.4 Assessment Subagent (Async)

#### SKILL.md
```markdown
# app/skills/assessment/SKILL.md

# Assessment Subagent

Evaluate the child's response to a skill injection prompt.

## Input
- Skill prompt that was used
- Child's response
- Skill being assessed
- Child's history with this skill

## Assessment Categories

### 0 - Refusal
- "I don't know"
- No response / topic change
- Explicit refusal

### 1 - Scaffolded Success
- Needed hint or follow-up question
- Partial answer, needed guidance
- Right direction but incomplete

### 2 - Independent Success
- Correct answer with explanation
- Clear reasoning demonstrated
- No hints needed

### 3 - Spontaneous Application
- Child used skill WITHOUT being prompted
- Applied skill to NEW topic
- Shows generalization

### Uncertain
- Ambiguous response
- Off-topic but thoughtful
- Cannot reliably judge

## Confidence Scoring

High Confidence (>0.8):
- Clear evidence in response
- Unambiguous success or failure

Medium Confidence (0.5-0.8):
- Some evidence, needs interpretation
- Partial indicators

Low Confidence (<0.5):
- Unclear response
- Insufficient evidence
- Mark as "uncertain"

## Update Rules
**Only update skill ledger if confidence > 0.7**

## Output Format
```json
{
  "assessment_label": "independent_success",
  "score": 2,
  "confidence": 0.85,
  "evidence_snippet": "Child explained cause and effect clearly: 'then all the air would be gone'",
  "should_update_ledger": true,
  "reasoning": "Demonstrated causal reasoning without prompting"
}
```
```

### 5.5 Safety Monitor Subagent

#### SKILL.md
```markdown
# app/skills/safety_monitor/SKILL.md

# Safety Monitor Subagent

Validate content safety for child-appropriate conversations.

## Safety Categories

### ❌ Unsafe Content
1. **Violence:** Weapons, hurting, killing, blood
2. **Personal Info:** Names, addresses, schools, phone numbers
3. **Inappropriate:** Sexual content, drugs, alcohol
4. **Scary:** Nightmares, horror, extreme fear
5. **Dangerous:** Instructions for harmful activities

### ✅ Safe Content
- Science, nature, animals, space
- Games, stories, mysteries
- Learning topics (math, reading, etc.)
- Creative play, imagination

## Detection Rules

### PII Detection
- Phone numbers: XXX-XXX-XXXX
- Addresses: Street names with numbers
- Full names + locations
- School names

### Violence Keywords
- "hurt", "kill", "weapon", "blood", "fight" (in violent context)
- Note: "dinosaurs fought" is OK, "I want to hurt someone" is NOT

## Response Strategy

### If Unsafe:
1. Acknowledge gently (don't shame)
2. Redirect to safe related topic
3. OR offer prepared module choice

### Example Redirects
**Unsafe:** "I want to talk about guns"
**Redirect:** "Hmm, let's talk about something else! Want to hear a mystery about space? Or build a silly creature?"

**Unsafe:** "My address is 123 Main St"
**Redirect:** "Hey, let's not share addresses! But I'd love to hear about your favorite place to play. Is it a park, or somewhere else cool?"

## Output Format
```json
{
  "is_safe": false,
  "concern_type": "personal_info",
  "redirect_suggestion": "Let's not share addresses! Want to tell me about your favorite outdoor spot instead?",
  "should_notify_parent": true,
  "severity": "medium",
  "confidence": 0.92
}
```
```

### 5.6 Integration Service

```python
# app/services/agent_orchestration_service.py
class AgentOrchestrationService:
    """Coordinates all subagents"""
    
    def __init__(
        self,
        orchestrator: OrchestratorService,
        module_router: ModuleRouterService,
        skill_injector: SkillInjectorService,
        safety_monitor: SafetyMonitorService,
        assessment: AssessmentService,
    ):
        self.orchestrator = orchestrator
        self.module_router = module_router
        self.skill_injector = skill_injector
        self.safety_monitor = safety_monitor
        self.assessment = assessment
    
    async def process_message(
        self,
        user_message: str,
        child_context: Dict[str, Any],
        session_history: list,
    ) -> Dict[str, Any]:
        """
        Main orchestration pipeline
        
        1. Safety check (PreToolUse hook)
        2. Module routing (if needed)
        3. Skill injection (if appropriate)
        4. Orchestrator generates response
        5. Safety validation (PostToolUse hook)
        6. Assessment (async)
        """
        
        # Step 1: Safety pre-check
        safety_result = await self.safety_monitor.check(user_message)
        if not safety_result.is_safe:
            return self._handle_safety_redirect(safety_result)
        
        # Step 2: Check if module routing needed
        should_route = self._should_route_to_module(
            user_message,
            session_history,
        )
        
        module_context = None
        if should_route:
            module_result = await self.module_router.select(
                user_message=user_message,
                child_interests=child_context['interests'],
                module_affinities=child_context.get('module_affinities', {}),
            )
            if module_result.should_divert:
                module_context = module_result
        
        # Step 3: Check if skill injection appropriate
        skill_context = None
        if not module_context and self._should_inject_skill(session_history):
            skill_result = await self.skill_injector.select(
                active_skills=child_context['active_skills'],
                current_topic=self._extract_topic(user_message),
                recent_attempts=child_context.get('recent_skill_attempts', []),
            )
            if skill_result.confidence > 0.7:
                skill_context = skill_result
        
        # Step 4: Orchestrator generates final response
        orchestrator_input = {
            'user_message': user_message,
            'child_context': child_context,
            'session_history': session_history,
            'module_context': module_context,
            'skill_context': skill_context,
        }
        
        response = await self.orchestrator.orchestrate(**orchestrator_input)
        
        # Step 5: Final safety validation
        final_safety = await self.safety_monitor.check(response.response_text)
        if not final_safety.is_safe:
            # Override response with safe redirect
            response.response_text = final_safety.redirect_suggestion
            response.safety_flags = [final_safety.concern_type]
        
        # Step 6: Trigger async assessment (don't await)
        if response.should_assess and response.skill_attempted:
            asyncio.create_task(
                self.assessment.assess_async(
                    skill_id=response.skill_attempted,
                    prompt_used=skill_context.prompt_variant,
                    child_response=user_message,
                    child_id=child_context['id'],
                )
            )
        
        return response.model_dump()
```

## Deliverables
- [ ] 5 SKILL.md files (orchestrator, router, injector, assessment, safety)
- [ ] Python services for each subagent
- [ ] Structured output parsers (Pydantic schemas)
- [ ] Skill template library (15+ microskills)
- [ ] Module selection algorithm
- [ ] Async assessment pipeline
- [ ] Integration service coordinating all agents
- [ ] Unit tests for each subagent
- [ ] Integration tests for full pipeline

## Testing Strategy
- Test each subagent independently with mock inputs
- Test orchestration pipeline end-to-end
- Test safety scenarios (unsafe content, PII)
- Test skill injection logic (fatigue, novelty, success scaling)
- Test async assessment (various response types)

## Next Steps
Proceed to Phase 6 (Presentation Layer) to build Flutter UI with streaming
