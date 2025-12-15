#!/bin/bash

# CORS Fix and Redeploy Script for EC2
# This script updates the backend with CORS support and redeploys

set -e

echo "🔧 CORS Fix and Redeploy Script"
echo "================================"

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found"
    echo "Please create .env file from .env.example"
    exit 1
fi

# Check if CORS_ORIGINS is in .env
if ! grep -q "CORS_ORIGINS" .env; then
    echo "📝 Adding CORS_ORIGINS to .env file..."
    echo "" >> .env
    echo "# CORS Configuration" >> .env
    echo "CORS_ORIGINS=*" >> .env
    echo "✅ CORS_ORIGINS added to .env"
else
    echo "✅ CORS_ORIGINS already exists in .env"
fi

# Display current CORS setting
CORS_VALUE=$(grep "CORS_ORIGINS" .env | cut -d '=' -f2)
echo "📋 Current CORS_ORIGINS: $CORS_VALUE"

# Stop existing containers
echo ""
echo "🛑 Stopping existing containers..."
docker-compose -f docker-compose.prod.yml down

# Rebuild the image
echo ""
echo "🔨 Rebuilding Docker image with CORS support..."
docker-compose -f docker-compose.prod.yml build --no-cache

# Start containers
echo ""
echo "🚀 Starting containers..."
docker-compose -f docker-compose.prod.yml up -d

# Wait for container to be healthy
echo ""
echo "⏳ Waiting for container to be healthy..."
sleep 10

# Check container status
echo ""
echo "📊 Container Status:"
docker ps | grep debt-collection-api || echo "❌ Container not running"

# Test health endpoint
echo ""
echo "🏥 Testing health endpoint..."
if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ Health check passed"
else
    echo "❌ Health check failed"
fi

# Test CORS headers
echo ""
echo "🔍 Testing CORS headers..."
CORS_HEADER=$(curl -s -I -X OPTIONS http://localhost:8000/api/cases \
    -H "Origin: http://example.com" \
    -H "Access-Control-Request-Method: GET" | grep -i "access-control-allow-origin" || echo "")

if [ -n "$CORS_HEADER" ]; then
    echo "✅ CORS headers present: $CORS_HEADER"
else
    echo "⚠️  CORS headers not found - checking logs..."
fi

# Show recent logs
echo ""
echo "📋 Recent logs:"
docker-compose -f docker-compose.prod.yml logs --tail=20 api

echo ""
echo "================================"
echo "✅ Deployment complete!"
echo ""
echo "Next steps:"
echo "1. Test from your frontend: fetch('http://your-ec2-ip/api/cases')"
echo "2. Check browser console for CORS errors"
echo "3. View logs: docker-compose -f docker-compose.prod.yml logs -f api"
echo ""
echo "To customize CORS origins for production:"
echo "  Edit .env and set: CORS_ORIGINS=https://your-frontend-domain.com"
echo "  Then run this script again"
