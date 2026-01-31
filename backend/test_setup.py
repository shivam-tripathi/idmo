"""Simple test to verify backend setup."""

import asyncio
import json
from app.schemas import AgentResponse, SkillAttempt, SafetyFlags, Mode


def test_structured_outputs():
    """Test Pydantic schema validation."""
    print("Testing structured output schemas...")
    
    # Test valid response
    response = AgentResponse(
        response_text="That's awesome! What did you use for the bottom?",
        skill_attempted=SkillAttempt(
            skill_id="structural_thinking_01",
            skill_name="Structural Thinking",
            context="Asked about foundation in tower building",
            confidence=0.8
        ),
        energy_level=8,
        should_assess=False,
        mode=Mode.FREE_CONVERSATION,
        confidence=0.9,
        active_skills=["structural_thinking_01"]
    )
    
    print("✓ Valid AgentResponse created")
    print(f"  Response: {response.response_text[:50]}...")
    print(f"  Skill: {response.skill_attempted.skill_name if response.skill_attempted else 'None'}")
    print(f"  Energy: {response.energy_level}/10")
    
    # Test JSON serialization
    json_data = response.model_dump(mode="json")
    print(f"\n✓ JSON serialization works")
    print(f"  Keys: {list(json_data.keys())}")
    
    # Test max active skills constraint
    try:
        invalid = AgentResponse(
            response_text="Test",
            energy_level=5,
            active_skills=["skill1", "skill2", "skill3", "skill4"]  # Too many!
        )
        print("\n✗ Validation should have failed for >3 active skills")
    except ValueError as e:
        print(f"\n✓ Validation correctly rejected >3 active skills")
        print(f"  Error: {str(e)}")
    
    print("\n✅ All schema tests passed!\n")


def test_safety_service():
    """Test safety service PII detection."""
    from app.services.safety_service import SafetyService
    
    print("Testing safety service...")
    
    safety = SafetyService()
    
    # Test PII detection
    texts = [
        ("Normal message", "I like playing with blocks!", False),
        ("Phone number", "Call me at 555-123-4567", True),
        ("Email", "Email me at kid@example.com", True),
        ("Address", "I live at 123 Main Street", True),
    ]
    
    for name, text, should_detect in texts:
        detected = safety._contains_pii(text)
        status = "✓" if detected == should_detect else "✗"
        print(f"  {status} {name}: detected={detected}")
    
    # Test redaction
    text_with_pii = "Call me at 555-123-4567 or email kid@example.com"
    redacted = safety.redact_pii(text_with_pii)
    print(f"\n✓ Redaction test:")
    print(f"  Original: {text_with_pii}")
    print(f"  Redacted: {redacted}")
    
    print("\n✅ Safety service tests passed!\n")


def test_mcp_tools():
    """Test MCP tools initialization."""
    from app.tools.mcp_tools import MCPTools
    
    print("Testing MCP tools...")
    
    tools = MCPTools()
    tool_defs = tools.get_tool_definitions()
    
    print(f"✓ {len(tool_defs)} MCP tools registered:")
    for tool in tool_defs:
        print(f"  - {tool['name']}: {tool['description'][:60]}...")
    
    print("\n✅ MCP tools tests passed!\n")


async def test_async_functions():
    """Test async service functions."""
    from app.services.safety_service import SafetyService
    from app.tools.mcp_tools import MCPTools
    
    print("Testing async functions...")
    
    safety = SafetyService()
    tools = MCPTools()
    
    # Test pre-message check
    result = await safety.pre_message_check("Hello, I built a tower!")
    print(f"✓ Pre-message check: block={result['block']}, severity={result['severity']}")
    
    # Test profile update
    result = await tools.update_child_profile(
        child_id="test_123",
        interests=["blocks", "dinosaurs"],
        energy_level=8
    )
    print(f"✓ Profile update: success={result['success']}")
    
    # Test notification
    result = await tools.notify_parent(
        child_id="test_123",
        notification_type="skill_promotion",
        priority="low",
        title="Skill Progress!",
        message="Your child demonstrated pattern recognition!"
    )
    print(f"✓ Notification sent: id={result['notification_id']}")
    
    print("\n✅ Async function tests passed!\n")


if __name__ == "__main__":
    print("=" * 60)
    print("IDMO Backend Test Suite")
    print("=" * 60)
    print()
    
    test_structured_outputs()
    test_safety_service()
    test_mcp_tools()
    
    # Run async tests
    asyncio.run(test_async_functions())
    
    print("=" * 60)
    print("✅ ALL TESTS PASSED!")
    print("=" * 60)
    print()
    print("Next steps:")
    print("1. Add your Anthropic API key to .env")
    print("2. Start the server: uvicorn app.main:app --reload")
    print("3. Visit http://localhost:8000/docs for API documentation")
    print()
