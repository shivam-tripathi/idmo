 IDMO Agent & Orchestration Architecture Audit

  > **Note:** Line numbers referenced below are from a pre-Phase-1 snapshot and may have
  > shifted. Use function/variable names to locate code. Additional findings from codebase
  > validation on 2026-02-15 are appended in the "ADDITIONAL FINDINGS" section.


  🎯 **Executive Summary**

  The agent system shows thoughtful design with excellent documentation and clear separation of
  concerns. The system is built around a single-agent architecture (Claude) that coordinates with
  conceptual "subagents" (defined as skills/prompts rather than separate API calls). The prompt
  engineering is strong, but critical subagent coordination logic is not implemented - the TODOs reveal
  this is mostly architectural scaffolding at present.
  Overall Grade: B- (Promising Design, Incomplete Implementation)
  • Prompt Engineering: A-
  • Architecture: B+
  • Implementation Completeness: C
  • Extensibility: A-
  • Performance: B


  ────────────────────────────────────────



  ✅ **STRENGTHS**

  1. Excellent Prompt Engineering & Documentation
  • Clear, comprehensive system prompts with concrete examples (CLAUDE.md, SKILL.md files)
  • Strong emphasis on "invisible teaching" - natural conversation over lecturing
  • Good constraint specification (1-3 sentences, age-appropriate vocab, energy tracking)
  • Examples show both good/bad patterns effectively
  • Structured output format well-defined with JSON schema

  2. Clean Architectural Layering
  • Protocol-based orchestration abstraction allows provider swapping
  • Clear separation: Routes → Orchestration → Claude Service → Safety
  • Dependency injection properly used
  • Character persona system cleanly integrated
  • Rate limiting and global error handling added

  3. Strong Safety Integration
  • Pre and post-message checks with blocking capability
  • Improved pattern matching (reduced false positives with context awareness)
  • PII redaction at multiple layers
  • Safety flags tracked in structured response
  • Parent notification triggers defined

  4. Context-Aware Memory Management
  • Privacy-first design (memory opt-in required)
  • Automatic PII redaction in storage layer
  • TTL-based retention policies
  • Conversation history limited to 10 turns (good for token management)
  • Session summaries for long-term context

  5. Thoughtful Skill System Design
  • Max 3 active skills (avoids saturation)
  • Skill ledger tracks attempts, successes, confidence
  • Assessment gated behind confidence thresholds (≥0.7)
  • Evidence-based evaluation categories
  • Async assessment pattern (non-blocking)


  ────────────────────────────────────────



  🔴 **CRITICAL GAPS: Implementation vs. Architecture**

  1. Subagent Coordination Not Implemented
  All three subagent methods in ClaudeService are stubs:

   backend/app/services/claude_service.py lines 340-389

  async def run_assessment(
      self,
      child_id: str,
      skill_id: str,
      skill_name: str,
      conversation_context: List[Dict[str, str]],
  ) -> Dict[str, Any]:
      """Run async assessment using assessment subagent.

      This is a non-blocking assessment that evaluates skill demonstration.
      """
      # TODO: Implement using assessment subagent SKILL.md
      # For now, return mock assessment
      return {
          "skill_id": skill_id,
          "skill_name": skill_name,
          "demonstrated": True,
          "confidence": 0.75,
          "evidence": "Child showed understanding in conversation",
          "should_update_ledger": True
      }
  async def route_to_module(
      self,
      child_profile: ChildProfile,
      energy_level: int,
      recent_topics: List[str],
  ) -> Optional[str]:
      """Use module router subagent to select prepared module.

      Returns:
          Module ID if a good match is found, None for free conversation
      """
      # TODO: Implement using module_router subagent SKILL.md
      return None
  async def inject_skill(
      self,
      current_message: str,
      skill_id: str,
      child_profile: ChildProfile,
      conversation_history: List[Dict[str, str]],
  ) -> str:
      """Use skill injector subagent to naturally inject a skill.

      Returns:
          Modified message with skill naturally embedded
      """
      # TODO: Implement using skill_injector subagent SKILL.md
      return current_message

  Impact: The orchestrator runs as a single monolithic prompt without the modular subagent coordination
  described in documentation. This means:
  • No module routing when energy drops
  • No skill injection optimization
  • No async assessment evaluation
  • All coordination logic left to main Claude prompt (token-heavy, brittle)

  2. Single-Agent Design Bottleneck
  Current architecture:

  User Message → Safety Check → Claude (with massive system prompt) → Safety Check → Response

  Orchestrator documentation describes a different architecture:

  User Message → Safety Monitor → Orchestrator
                                      ↓
                          ┌───────────┴───────────┐
                          │                       │
                      Skill Injector      Module Router
                          │                       │
                          └───────────┬───────────┘
                                      ↓
                              Claude Generation
                                      ↓
                              Assessment Agent (async)

  Current implementation uses Option 1 (all-in-one), but documentation describes Option 2 (coordinated
  subagents).

  ────────────────────────────────────────



  🟠 **ARCHITECTURAL CONCERNS**

  3. Prompt Engineering Trade-offs
  The main system prompt (_build_system_prompt) combines:
  • Character persona (variable length)
  • Engine rules (~50 lines)
  • Structured output schema
  • Child context (age, interests, skills)
  • Active skills instruction

  Total: ~200-300 tokens per request before conversation history.
  With 10-turn history (avg 50 tokens/turn), each request uses ~700-800 tokens just for context. For a
  4096 token model, this leaves only ~3300 tokens for Claude's response - that's barely enough for the
  required JSON structure plus conversational response.
  Issue: No token budget management. Long character personas or many active skills could exceed limits.
  4. Skill Injection is Fully Implicit
  The current design relies entirely on the LLM to:
  1. Decide when to inject skills
  2. Choose which active skill to target
  3. Embed it naturally
  4. Self-assess injection quality

  From orchestrator prompt:

   backend/app/prompts/CLAUDE.md lines 220-235

  ## STRUCTURED OUTPUT
  You MUST respond ONLY with JSON in this exact format:
  {
    "response_text": "Your message to the child here",
    "skill_attempted": {
      "skill_id": "skill_id_here",
      "skill_name": "Skill Name",
      "context": "How you embedded it naturally",
      "confidence": 0.75
    },
    "energy_level": 7,
    "should_assess": false,
    "mode": "free_conversation",
    "confidence": 0.9,
    "active_skills": ["skill_id_1", "skill_id_2"]
  }

  Problem: No deterministic constraints on:
  • When skills are injected (could saturate or never trigger)
  • Which skill is chosen (could ignore active_skills)
  • Quality threshold enforcement (LLM self-reports confidence)

  Recommendation: Implement explicit skill injection subagent that:
  • Takes current response draft
  • Checks if injection is appropriate (energy ≥ 6, ≥3 turns since last)
  • Modifies response with skill element
  • Returns structured injection metadata

  5. Assessment System Runs But Does Nothing

   backend/app/api/websocket.py lines 292-311

  # Trigger assessment if needed
  if response.get("should_assess"):
      skill_attempted = response.get("skill_attempted")
      if skill_attempted:
          # Run assessment asynchronously (don't await)
          # In production, use background task queue
          logger.info(f"Triggering assessment for skill: {skill_attempted.get('skill_id')} in session:
  {session_id}")
          if self.persistence_service is not None:
              await self.persistence_service.create_assessment(
                  child_id=child_id,
                  session_id=session_id,
                  message_id=message_id,
                  skill_attempted=skill_attempted,
              )
              await self.persistence_service.record_skill_attempt(
                  child_id=child_id,
                  skill_id=skill_attempted.get("skill_id"),
                  confidence=float(skill_attempted.get("confidence", 0.0) or 0.0),
                  evidence=skill_attempted.get("context"),
              )

  Assessment is logged but never evaluated. The run_assessment() method is never called. This means:
  • Skill ledger updates based on self-reported confidence (not validated)
  • No distinction between independent/scaffolded/spontaneous demonstration
  • Assessment agent's careful rubric never used

  6. No Module System Implemented
  While module routing agent is documented, there's:
  • No module database/storage
  • No module selection logic
  • No module transition handling
  • route_to_module() always returns None

  This means low-energy/disengaged children get no intervention.

  ────────────────────────────────────────



  🟡 **DESIGN CONCERNS**

  7. Energy Level Estimation is Subjective
  LLM self-reports energy level with minimal guidance:

  - 8-10: Very engaged, excited, lots to say
  - 5-7: Engaged, participating normally
  - 3-4: Low energy, short responses
  - 1-2: Disengaged, needs intervention

  Problem: No validation, no historical tracking for calibration, no feedback loop. Energy estimate
  drives critical decisions (module routing, skill injection) but has no ground truth.
  Recommendation:
  • Add heuristic calculation: energy = min(10, response_length/10 + question_count*2 +
    enthusiasm_markers)
  • Use LLM estimate as secondary signal
  • Track calibration over time

  8. Memory Opt-In Paradox
  From persistence_service.py:

   backend/app/services/persistence_service.py lines 154-155

  store_text = bool(child.get("memory_opt_in", False))
  redacted = _redact_text(user_text) if store_text else None

  If memory is opted out, conversation history is empty. But the system prompt includes:

   backend/app/services/claude_service.py lines 66-68

  # Build system prompt
  if system_prompt is None:
      system_prompt = await self._build_system_prompt(child_profile, character_id)

  The prompt is built from child_profile which depends on stored history. Memory opt-out breaks
  personalization.
  Resolution needed: Document trade-off or implement ephemeral in-memory history for session (cleared on
   logout).
  9. No Conversation Quality Metrics
  System has no feedback loop to improve prompts. Missing:
  • Average turn length over time
  • Skill injection acceptance rate (does child engage?)
  • Energy level prediction accuracy
  • Parent satisfaction signals

  Without metrics, prompt engineering is flying blind.
  10. Character Persona Integration is Shallow

   backend/app/services/claude_service.py lines 210-218

  # 1. Character Persona (The "Who")
  persona_section = ""
  if character_id:
      character = await self.character_service.get_by_id(character_id)
      if character:
          persona_section = f"## YOUR PERSONA\n{character.persona_prompt}\n"
  if not persona_section:
      persona_section = "## YOUR PERSONA\nYou are a friendly and curious AI companion for children."

  Character persona is just concatenated to prompt. No:
  • Persona-specific example conversations
  • Vocabulary/tone adjustment per character
  • Skill coaching style variation

  Characters will feel similar despite different prompts.

  ────────────────────────────────────────



  🔵 **ADDITIONAL FINDINGS (Codebase Validation, 2026-02-15)**

  11. Subagent Prompt Files Exist But Are Never Loaded
  Five SKILL.md files exist under backend/app/skills/:
  • assessment/SKILL.md — assessment rubric with evidence categories
  • module_router/SKILL.md — module selection criteria
  • skill_injector/SKILL.md — injection strategy and examples
  • safety_monitor/SKILL.md — safety monitoring prompt
  • orchestrator/SKILL.md — main orchestration prompt

  None of these are loaded at runtime. _build_system_prompt() constructs the prompt inline.
  Similarly, backend/app/prompts/CLAUDE.md (7.5KB) exists with a comprehensive orchestrator
  prompt but is not read by any code path.

  Impact: Careful prompt engineering effort is sitting unused. Any milestone that builds skill
  templates or assessment prompts must decide whether to use these files or replace them.

  12. MCP Tools Have Mock Implementations
  backend/app/tools/mcp_tools.py (394 lines) defines 4 tools:
  • UpdateChildProfile — stores energy_history but doesn't trigger real profile updates
  • SelectPreparedModule — always returns None ("Implement actual module selection algorithm")
  • NotifyParent — logs but doesn't send notifications
  • RecordSkillAttempt — functional (writes to DB)

  Only RecordSkillAttempt does real work. The others are scaffolding.

  13. Assessment Is Persisted But Never Evaluated
  Clarification on finding #5: voice.py and websocket.py both call create_assessment() +
  record_skill_attempt() when should_assess=True. This writes to the DB. But the confidence
  value written comes from the LLM's self-reported score — run_assessment() (the evaluation
  step that would apply a rubric) is never invoked. The distinction matters for implementation:
  "triggering" already works; "evaluating" does not.


  ────────────────────────────────────────



  🟢 **IMPLEMENTATION QUALITY**

  Good:
  • Clean code organization, well-commented
  • Proper async/await usage throughout
  • Error handling with specific exception types
  • Logging at appropriate levels
  • Type hints used consistently
  • Fixed previous bugs (await missing, variable scoping)

  Areas for improvement:
  • No unit tests for orchestration logic
  • No integration tests for full conversation flow
  • Mock assessment data could mislead testing


  ────────────────────────────────────────



  📊 **PERFORMANCE ANALYSIS**

  Latency Breakdown (estimated):
  1. WebSocket receive: ~5ms
  2. Persistence (create_turn): ~20ms
  3. Get conversation history: ~30ms
  4. Build system prompt: ~5ms
  5. Safety pre-check: ~2ms
  6. Claude API call (streaming first token): ~800-1500ms ⚠️
  7. Total stream: ~2-4s
  8. Persistence (complete_turn): ~20ms
  9. Safety post-check: ~2ms
  10. Assessment (async, not blocking): ~500ms

  Total user-facing latency: ~2.5-5 seconds (dominated by LLM)
  Token usage per turn:
  • System prompt: ~250 tokens
  • Conversation history (10 turns): ~500 tokens
  • User message: ~50 tokens
  • Input total: ~800 tokens
  • Claude response: ~150 tokens (JSON + message)
  • Total per turn: ~950 tokens

  At 1M tokens/month free tier (Ollama), this is ~1050 conversations. For production with Anthropic
  ($0.003/1k input tokens), $2.40 per 1000 turns.
  Optimization opportunities:
  • Compress conversation history (summarization every 5 turns)
  • Cache system prompt per character
  • Stream response incrementally (already done ✅)


  ────────────────────────────────────────



  🎯 **RECOMMENDATIONS BY PRIORITY**

  P0 - Critical for Production:
  1. Implement skill injection subagent or simplify architecture to match current single-agent reality
  2. Add token budget monitoring and truncation logic
  3. Connect assessment agent or remove assessment scaffolding
  4. Memory opt-out clarity: Document that opt-out disables personalization
  5. Add conversation quality metrics logging

  P1 - Significant Value:
  6. Implement module routing with simple fallback module set
  7. Add energy level validation with heuristic cross-check
  8. Character persona enhancement with style/vocabulary templates
  9. Session-level monitoring (detect stuck conversations, repetition)

  P2 - Nice to Have:
  10. Prompt A/B testing framework
  11. Parent feedback loop integration
  12. Multi-model fallback (Anthropic→Ollama if API down)
  13. Skill injection acceptance tracking


  ────────────────────────────────────────



  🏗️ **ARCHITECTURAL RECOMMENDATION**

  You have two paths forward:
  Option A: Embrace Single-Agent (Simpler)
  • Remove subagent method stubs
  • Consolidate all logic into main prompt
  • Add token budget management
  • Focus on prompt engineering quality
  • Pros: Simpler, fewer moving parts, easier to debug
  • Cons: Less flexible, token-heavy, harder to optimize

  Option B: Implement True Subagent Coordination (Your Original Vision)
  • Implement skill injector as separate Claude call
  • Implement assessment agent as separate Claude call (async)
  • Implement module router as separate Claude call
  • Add orchestration state machine
  • Pros: Modular, optimizable, matches documentation
  • Cons: More complex, higher latency, more tokens overall

  My recommendation: Option A for MVP, then migrate to Option B selectively (start with assessment agent
   async).

  ────────────────────────────────────────



  💡 **TACTICAL IMPROVEMENTS**

  Quick Win #1: Add Skill Injection Throttle (30 min)

  # In ClaudeService._build_system_prompt
  turns_since_injection = session_metadata.get("turns_since_skill_injection", 999)
  if turns_since_injection < 3:
      context_section += "\n⚠️ SKIP SKILL INJECTION THIS TURN (too soon)\n"

  Quick Win #2: Add Token Budget Check (1 hour)

  def _check_token_budget(self, system_prompt, messages):
      est_tokens = len(system_prompt)//4 + sum(len(m["content"])//4 for m in messages)
      if est_tokens > 3000:
          logger.warning(f"High token usage: {est_tokens}")
          # Truncate conversation_history to fit

  Quick Win #3: Log Conversation Metrics (30 min)

  metrics = {
      "turn_count": len(conversation_history)//2,
      "avg_child_msg_length": ...,
      "skill_injection_rate": ...,
      "energy_trend": ...,
  }
  await persistence.log_session_metrics(session_id, metrics)


  ────────────────────────────────────────



  **FINAL VERDICT**

  The agent architecture is well-designed on paper but 30-40% implemented. The prompt engineering is
  excellent, safety integration is solid, and the database schema is well-thought-out. However, the core
   value proposition - "Interest-Driven Microskill Orchestration" - is currently just skillful prompting
   without orchestration.
  To ship a production-ready system, you need to either:
  1. Simplify the architecture to match current implementation (single-agent with great prompts), OR
  2. Complete the subagent coordination as designed

  Both are valid paths. Path #1 is faster to production, Path #2 is more aligned with the IDMO vision of
   adaptive, intelligent coaching.
  The system will work today for basic conversations, but won't deliver on adaptive skill coaching,
  energy-responsive module selection, or rigorous skill assessment without the missing pieces.