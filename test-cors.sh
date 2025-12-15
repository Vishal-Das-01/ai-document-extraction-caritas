#!/bin/bash

# Test CORS Configuration
echo "🔍 Testing CORS Configuration..."
echo "================================"

# Test 1: Simple GET request with Origin header
echo ""
echo "Test 1: GET request with Origin header"
echo "---------------------------------------"
curl -i http://localhost:8000/api/cases \
  -H "Origin: http://example.com" \
  2>/dev/null | grep -i "access-control"

# Test 2: OPTIONS preflight request
echo ""
echo "Test 2: OPTIONS preflight request"
echo "----------------------------------"
curl -i -X OPTIONS http://localhost:8000/api/cases \
  -H "Origin: http://example.com" \
  -H "Access-Control-Request-Method: GET" \
  -H "Access-Control-Request-Headers: Content-Type" \
  2>/dev/null | grep -i "access-control"

# Test 3: Check if server is running
echo ""
echo "Test 3: Health check"
echo "--------------------"
curl -s http://localhost:8000/health | python3 -m json.tool 2>/dev/null || echo "Server not responding"

echo ""
echo "================================"
echo "✅ CORS test complete"
echo ""
echo "Expected headers:"
echo "  - access-control-allow-origin: *"
echo "  - access-control-allow-methods: *"
echo "  - access-control-allow-headers: *"
echo "  - access-control-allow-credentials: true"
