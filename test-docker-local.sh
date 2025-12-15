#!/bin/bash

# Test Docker deployment locally

set -e

echo "========================================="
echo "Testing Docker Deployment Locally"
echo "========================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running!"
    echo ""
    echo "Please start Docker Desktop and try again."
    exit 1
fi

echo "✓ Docker is running"
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "Creating .env from example..."
    cp .env.example .env
    echo "⚠️  Please update .env with your AWS credentials"
    echo ""
fi

# Stop any existing containers
echo "1. Stopping existing containers..."
docker compose -f docker-compose.prod.yml down 2>/dev/null || true

# Build the image
echo "2. Building Docker image..."
docker compose -f docker-compose.prod.yml build

# Start the container
echo "3. Starting container..."
docker compose -f docker-compose.prod.yml up -d

# Wait for container to be ready
echo "4. Waiting for application to start..."
sleep 5

# Check if container is running
if docker ps | grep -q debt-collection-api; then
    echo "✓ Container is running"
else
    echo "❌ Container failed to start"
    echo ""
    echo "Checking logs..."
    docker compose -f docker-compose.prod.yml logs
    exit 1
fi

# Test the API
echo "5. Testing API..."
sleep 2

HEALTH_CHECK=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/health 2>/dev/null)

if [ "$HEALTH_CHECK" = "200" ]; then
    echo "✓ API is responding correctly!"
else
    echo "⚠ API returned status code: $HEALTH_CHECK"
    echo ""
    echo "Checking logs..."
    docker compose -f docker-compose.prod.yml logs --tail=50
fi

echo ""
echo "========================================="
echo "✓ Docker Test Complete!"
echo "========================================="
echo ""
echo "Your API is running at:"
echo "  http://localhost"
echo ""
echo "Test endpoints:"
echo "  curl http://localhost/health"
echo "  open http://localhost/docs"
echo ""
echo "View logs:"
echo "  docker compose -f docker-compose.prod.yml logs -f"
echo ""
echo "Stop container:"
echo "  docker compose -f docker-compose.prod.yml down"
echo ""
