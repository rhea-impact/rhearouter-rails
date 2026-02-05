#!/bin/bash
# Example API calls for RheaRouter Rails

BASE_URL="${BASE_URL:-http://localhost:3000}"
API_KEY="${API_KEY:-your-api-key}"

echo "=== RheaRouter Rails API Tests ==="
echo ""

# Health check
echo "1. Health Check"
curl -s "$BASE_URL/health" | jq .
echo ""

# Readiness check
echo "2. Readiness Check"
curl -s "$BASE_URL/health/ready" | jq .
echo ""

# System status
echo "3. System Status"
curl -s "$BASE_URL/status" | jq .
echo ""

# List models
echo "4. List Models"
curl -s "$BASE_URL/v1/models" \
  -H "Authorization: Bearer $API_KEY" | jq .
echo ""

# Chat completion - simple text
echo "5. Chat Completion (Text)"
curl -s -X POST "$BASE_URL/v1/chat/completions" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "llama3.1:8b",
    "messages": [
      {"role": "user", "content": "Say hello in one sentence"}
    ]
  }' | jq .
echo ""

# Chat completion - reasoning
echo "6. Chat Completion (Reasoning)"
curl -s -X POST "$BASE_URL/v1/chat/completions" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "deepseek-r1:8b",
    "messages": [
      {"role": "user", "content": "What is 15 * 24?"}
    ]
  }' | jq .
echo ""

# Rate limit test
echo "7. Rate Limit Test (rapid fire)"
for i in {1..5}; do
  echo "Request $i:"
  curl -s -X POST "$BASE_URL/v1/chat/completions" \
    -H "Authorization: Bearer $API_KEY" \
    -H "Content-Type: application/json" \
    -d '{
      "model": "llama3.1:8b",
      "messages": [{"role": "user", "content": "Hi"}]
    }' | jq -c '{status: .error.code // "ok", message: .error.message // "success"}'
  sleep 0.5
done
echo ""

echo "=== Tests Complete ==="
