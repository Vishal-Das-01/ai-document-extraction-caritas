#!/bin/bash

# CORS Diagnostic Script for EC2 Deployment
echo "🔍 CORS Diagnostic Tool for EC2"
echo "================================"

# Get EC2 public IP (if available)
EC2_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo "localhost")
echo "📍 EC2 IP: $EC2_IP"

# Check if .env has CORS_ORIGINS
echo ""
echo "1️⃣ Checking .env configuration..."
echo "-----------------------------------"
if [ -f .env ]; then
    if grep -q "CORS_ORIGINS" .env; then
        CORS_VALUE=$(grep "CORS_ORIGINS" .env | cut -d '=' -f2)
        echo "✅ CORS_ORIGINS found: $CORS_VALUE"
    else
        echo "❌ CORS_ORIGINS not found in .env"
        echo "   Adding CORS_ORIGINS=* to .env..."
        echo "" >> .env
        echo "# CORS Configuration" >> .env
        echo "CORS_ORIGINS=*" >> .env
        echo "✅ CORS_ORIGINS added"
    fi
else
    echo "❌ .env file not found"
fi

# Check Docker containers
echo ""
echo "2️⃣ Checking Docker containers..."
echo "-----------------------------------"
if docker ps | grep -q "debt-collection-api"; then
    echo "✅ Backend container is running"
    CONTAINER_ID=$(docker ps | grep "debt-collection-api" | awk '{print $1}')
    
    # Check environment variable in container
    echo ""
    echo "   Checking CORS_ORIGINS in container..."
    CONTAINER_CORS=$(docker exec $CONTAINER_ID env | grep CORS_ORIGINS || echo "NOT_FOUND")
    if [ "$CONTAINER_CORS" != "NOT_FOUND" ]; then
        echo "   ✅ $CONTAINER_CORS"
    else
        echo "   ❌ CORS_ORIGINS not set in container"
        echo "   ⚠️  Container needs to be rebuilt!"
    fi
else
    echo "❌ Backend container is not running"
fi

# Test CORS headers
echo ""
echo "3️⃣ Testing CORS headers..."
echo "-----------------------------------"

# Test with localhost
echo "   Testing http://localhost:8000..."
CORS_HEADER=$(curl -s -I http://localhost:8000/health \
    -H "Origin: http://example.com" 2>/dev/null | grep -i "access-control-allow-origin" || echo "")

if [ -n "$CORS_HEADER" ]; then
    echo "   ✅ CORS headers present: $CORS_HEADER"
else
    echo "   ❌ CORS headers NOT found"
fi

# Test OPTIONS request
echo ""
echo "   Testing OPTIONS preflight..."
OPTIONS_RESPONSE=$(curl -s -I -X OPTIONS http://localhost:8000/api/cases \
    -H "Origin: http://example.com" \
    -H "Access-Control-Request-Method: GET" 2>/dev/null | grep -i "access-control" || echo "")

if [ -n "$OPTIONS_RESPONSE" ]; then
    echo "   ✅ OPTIONS request successful"
    echo "$OPTIONS_RESPONSE" | sed 's/^/      /'
else
    echo "   ❌ OPTIONS request failed"
fi

# Check port accessibility
echo ""
echo "4️⃣ Checking port accessibility..."
echo "-----------------------------------"
if netstat -tuln 2>/dev/null | grep -q ":80 "; then
    echo "✅ Port 80 is listening"
elif ss -tuln 2>/dev/null | grep -q ":80 "; then
    echo "✅ Port 80 is listening"
else
    echo "⚠️  Port 80 status unknown (netstat/ss not available)"
fi

# Check Docker logs for errors
echo ""
echo "5️⃣ Recent Docker logs (last 10 lines)..."
echo "-----------------------------------"
if [ -n "$CONTAINER_ID" ]; then
    docker logs --tail 10 $CONTAINER_ID 2>&1 | sed 's/^/   /'
else
    echo "   ⚠️  Container not running"
fi

# Summary and recommendations
echo ""
echo "================================"
echo "📋 SUMMARY & RECOMMENDATIONS"
echo "================================"

NEEDS_REBUILD=false

if ! grep -q "CORS_ORIGINS" .env 2>/dev/null; then
    echo "❌ Add CORS_ORIGINS to .env file"
    NEEDS_REBUILD=true
fi

if [ "$CONTAINER_CORS" == "NOT_FOUND" ]; then
    echo "❌ Container doesn't have CORS_ORIGINS - needs rebuild"
    NEEDS_REBUILD=true
fi

if [ -z "$CORS_HEADER" ]; then
    echo "❌ CORS headers not being sent - check FastAPI middleware"
    NEEDS_REBUILD=true
fi

if [ "$NEEDS_REBUILD" = true ]; then
    echo ""
    echo "🔧 RECOMMENDED ACTIONS:"
    echo "   1. Ensure CORS_ORIGINS is in .env"
    echo "   2. Rebuild and restart containers:"
    echo "      docker-compose -f docker-compose.prod.yml down"
    echo "      docker-compose -f docker-compose.prod.yml build --no-cache"
    echo "      docker-compose -f docker-compose.prod.yml up -d"
    echo "   3. Run this diagnostic again to verify"
else
    echo "✅ CORS appears to be configured correctly!"
    echo ""
    echo "If you're still getting CORS errors in browser:"
    echo "   1. Check browser console for exact error"
    echo "   2. Verify frontend is using correct backend URL"
    echo "   3. Check if there's a reverse proxy (nginx) stripping headers"
    echo "   4. Try accessing from browser: http://$EC2_IP/health"
fi

echo ""
echo "================================"
