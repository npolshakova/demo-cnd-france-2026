#!/usr/bin/env bash
# Test MCP gateway with MCP Inspector
# MCP Inspector should auto-discover OAuth and prompt for login

set -e

GATEWAY_URL="${GATEWAY_URL:-http://172.18.255.201:8080/mcp}"

echo "🔍 Testing with MCP Inspector"
echo "=============================="
echo ""
echo "Gateway URL: $GATEWAY_URL"
echo ""
echo "MCP Inspector will:"
echo "  1. Fetch resource metadata from the gateway"
echo "  2. Auto-discover OAuth endpoints"
echo "  3. Prompt you to sign in (alice or bob)"
echo "  4. Connect to the MCP server"
echo ""
echo "Expected behavior:"
echo "  ✅ Alice (kube-dev group) → Should see tools and can make calls"
echo "  ❌ Bob (no groups) → Should get 401 Unauthorized"
echo ""
echo "Press Enter to launch MCP Inspector..."
read

# Launch MCP Inspector with the gateway URL
npx @modelcontextprotocol/inspector "$GATEWAY_URL"
