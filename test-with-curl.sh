#!/usr/bin/env bash
# Test MCP gateway with curl using OAuth token

set -e

GATEWAY_URL="${GATEWAY_URL:-http://localhost:8080}"

echo "🧪 Testing MCP Gateway with OAuth"
echo "=================================="
echo ""

# Step 1: Get token interactively
echo "📝 Step 1: Sign in to get token..."
TOKEN=$(./login-interactive.sh)

if [ -z "$TOKEN" ]; then
  echo "❌ Failed to get token" >&2
  exit 1
fi

echo ""
echo "✅ Got token!"
echo ""

# Decode and show user info
USERNAME=$(echo "$TOKEN" | cut -d. -f2 | base64 -d 2>/dev/null | jq -r '.preferred_username // .email')
GROUPS=$(echo "$TOKEN" | cut -d. -f2 | base64 -d 2>/dev/null | jq -r '.groups // [] | join(", ")')

echo "👤 Signed in as: $USERNAME"
echo "👥 Groups: $GROUPS"
echo ""

# Step 2: Test MCP request
echo "📤 Step 2: Making MCP request to gateway..."
echo ""

MCP_REQUEST='{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "tools/list"
}'

RESPONSE=$(curl -s -X POST "$GATEWAY_URL/mcp" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "$MCP_REQUEST" 2>&1)

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$GATEWAY_URL/mcp" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "$MCP_REQUEST")

echo "HTTP Status: $HTTP_CODE"
echo ""

if [ "$HTTP_CODE" = "200" ]; then
  echo "✅ Request ALLOWED!"
  echo ""
  echo "Response:"
  echo "$RESPONSE" | jq '.' 2>/dev/null || echo "$RESPONSE"
elif [ "$HTTP_CODE" = "401" ]; then
  echo "❌ Request DENIED - 401 Unauthorized"
  echo ""
  echo "This means the user '$USERNAME' is not in an authorized group (kube-dev or kube-admin)"
  echo "User groups: $GROUPS"
elif [ "$HTTP_CODE" = "403" ]; then
  echo "❌ Request DENIED - 403 Forbidden"
  echo ""
  echo "Authorization policy denied the request"
else
  echo "⚠️  Unexpected status code: $HTTP_CODE"
  echo ""
  echo "Response:"
  echo "$RESPONSE"
fi
