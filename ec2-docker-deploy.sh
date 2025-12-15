#!/bin/bash

# EC2 Docker Deployment Script
# Run this after ec2-docker-setup.sh and re-login

set -e

echo "========================================="
echo "Deploying with Docker"
echo "========================================="
echo ""

# Check if .env exists
if [ ! -f .env ]; then
    echo "Creating .env file from example..."
    cp .env.example .env
    echo ""
    echo "⚠️  IMPORTANT: Edit .env file with your AWS credentials"
    echo "Run: nano .env"
    echo ""
    read -p "Press Enter after you've configured .env..."
fi

# Stop and remove existing containers
echo "1. Stopping existing containers..."
docker compose -f docker-compose.prod.yml down 2>/dev/null || true

# Build the image
echo "2. Building Docker image..."
docker compose -f docker-compose.prod.yml build

# Start the container
echo "3. Starting container..."
docker compose -f docker-compose.prod.yml up -d

# Wait for container to be healthy
echo "4. Waiting for application to start..."
sleep 10

# Check container status
echo "5. Checking container status..."
docker compose -f docker-compose.prod.yml ps

echo ""
echo "========================================="
echo "✓ Deployment Complete!"
echo "========================================="
echo ""

# Get public IP
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null)

if [ -z "$PUBLIC_IP" ]; then
    echo "Could not retrieve EC2 public IP automatically."
    echo "Get your IP with: curl http://169.254.169.254/latest/meta-data/public-ipv4"
    PUBLIC_IP="YOUR_EC2_IP"
else
    echo "Your API is running at:"
    echo "  http://$PUBLIC_IP"
    echo ""
    
    # Test the API
    echo "Testing API health endpoint..."
    sleep 2
    HEALTH_CHECK=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:80/health 2>/dev/null)
    
    if [ "$HEALTH_CHECK" = "200" ]; then
        echo "✓ API is responding correctly!"
    else
        echo "⚠ API returned status code: $HEALTH_CHECK"
        echo "Check logs with: docker compose -f docker-compose.prod.yml logs -f"
    fi
fi

echo ""
echo "Useful Commands:"
echo "  - View logs: docker compose -f docker-compose.prod.yml logs -f"
echo "  - Stop: docker compose -f docker-compose.prod.yml down"
echo "  - Restart: docker compose -f docker-compose.prod.yml restart"
echo "  - Status: docker compose -f docker-compose.prod.yml ps"
echo ""
echo "Test your API:"
echo "  curl http://localhost/health"
echo "  curl http://$PUBLIC_IP/health"
echo ""
echo "Access API docs in browser:"
echo "  http://$PUBLIC_IP/docs"
echo ""
