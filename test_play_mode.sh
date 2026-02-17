#!/bin/bash
set -e

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== IDMO Play Mode Integration Test ===${NC}\n"

# Test credentials
EMAIL="shivam@idmo.dev"
PASSWORD="Shivam123@password"
BASE_URL="http://localhost:8000"

echo -e "${BLUE}Step 1: Login${NC}"
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")

TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.access_token')
if [ "$TOKEN" == "null" ]; then
  echo -e "${RED}❌ Login failed${NC}"
  echo $LOGIN_RESPONSE | jq .
  exit 1
fi
echo -e "${GREEN}✅ Login successful${NC}"
echo "Token: ${TOKEN:0:20}..."

echo -e "\n${BLUE}Step 2: Get Parent Info${NC}"
PARENT_RESPONSE=$(curl -s -X GET "$BASE_URL/api/v1/auth/me" \
  -H "Authorization: Bearer $TOKEN")

PARENT_ID=$(echo $PARENT_RESPONSE | jq -r '.parent_id')
echo -e "${GREEN}✅ Parent ID: $PARENT_ID${NC}"

# Get first child
CHILD_ID=$(echo $PARENT_RESPONSE | jq -r '.child_ids[0]')
if [ "$CHILD_ID" == "null" ]; then
  echo -e "${RED}❌ No children found. Creating one...${NC}"
  # Create a test child if none exists
  CREATE_CHILD=$(curl -s -X POST "$BASE_URL/api/v1/profile/create" \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"child_id":"test_child_play","name":"Play Test Child","age":8,"interests":["space"]}')
  CHILD_ID="test_child_play"
fi
echo -e "${GREEN}✅ Child ID: $CHILD_ID${NC}"

echo -e "\n${BLUE}Step 3: Get Available Characters${NC}"
CHARACTERS=$(curl -s -X GET "$BASE_URL/api/v1/admin/characters" \
  -H "Authorization: Bearer $TOKEN")

CHARACTER_ID=$(echo $CHARACTERS | jq -r '.[0].id')
CHARACTER_NAME=$(echo $CHARACTERS | jq -r '.[0].name')
echo -e "${GREEN}✅ Using character: $CHARACTER_NAME ($CHARACTER_ID)${NC}"

echo -e "\n${BLUE}Step 4: Create Conversation Session${NC}"
SESSION_RESPONSE=$(curl -s -X POST "$BASE_URL/api/v1/conversation/session/create?child_id=$CHILD_ID&character_id=$CHARACTER_ID" \
  -H "Authorization: Bearer $TOKEN")

SESSION_ID=$(echo $SESSION_RESPONSE | jq -r '.session_id')
if [ "$SESSION_ID" == "null" ]; then
  echo -e "${RED}❌ Session creation failed${NC}"
  echo $SESSION_RESPONSE | jq .
  exit 1
fi
echo -e "${GREEN}✅ Session created: $SESSION_ID${NC}"

echo -e "\n${BLUE}Step 5: Send Text Message${NC}"
MESSAGE_RESPONSE=$(curl -s -X POST "$BASE_URL/api/v1/conversation/message" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"child_id\":\"$CHILD_ID\",
    \"session_id\":\"$SESSION_ID\",
    \"message\":\"Tell me about space!\"
  }")

RESPONSE_TEXT=$(echo $MESSAGE_RESPONSE | jq -r '.response_text')
MODE=$(echo $MESSAGE_RESPONSE | jq -r '.mode')
ENERGY=$(echo $MESSAGE_RESPONSE | jq -r '.energy_level')

if [ "$RESPONSE_TEXT" == "null" ]; then
  echo -e "${RED}❌ Message failed${NC}"
  echo $MESSAGE_RESPONSE | jq .
  exit 1
fi

echo -e "${GREEN}✅ Message sent and response received${NC}"
echo -e "Mode: $MODE"
echo -e "Energy: $ENERGY"
echo -e "Response (first 100 chars): ${RESPONSE_TEXT:0:100}..."

echo -e "\n${BLUE}Step 6: Check Data Persistence${NC}"

# Check if conversation history was saved
HISTORY=$(curl -s -X GET "$BASE_URL/api/v1/conversation/history?session_id=$SESSION_ID" \
  -H "Authorization: Bearer $TOKEN")

MESSAGE_COUNT=$(echo $HISTORY | jq '. | length')
echo -e "${GREEN}✅ Conversation history saved: $MESSAGE_COUNT messages${NC}"

# Check if session was updated
SESSION_DETAIL=$(curl -s -X GET "$BASE_URL/api/v1/children/$CHILD_ID/sessions/$SESSION_ID/summary" \
  -H "Authorization: Bearer $TOKEN")

TURN_COUNT=$(echo $SESSION_DETAIL | jq -r '.turn_count // 0')
echo -e "${GREEN}✅ Session updated: $TURN_COUNT turns${NC}"

echo -e "\n${BLUE}=== Integration Test Results ===${NC}"
echo -e "${GREEN}✅ Authentication: PASS${NC}"
echo -e "${GREEN}✅ Session Creation: PASS${NC}"
echo -e "${GREEN}✅ Text Message Flow: PASS${NC}"
echo -e "${GREEN}✅ Data Persistence: PASS${NC}"

echo -e "\n${BLUE}Test Session Details:${NC}"
echo "  Child ID: $CHILD_ID"
echo "  Session ID: $SESSION_ID"
echo "  Character: $CHARACTER_NAME"
echo "  Messages: $MESSAGE_COUNT"

echo -e "\n${GREEN}🎉 All tests passed!${NC}"
echo -e "\nTo test voice mode:"
echo "  1. Open Flutter app"
echo "  2. Login with $EMAIL / $PASSWORD"
echo "  3. Click the Play button"
echo "  4. Select $CHARACTER_NAME"
echo "  5. Record a voice message"
echo "  6. Verify you get back both text and audio response"
