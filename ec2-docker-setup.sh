#!/bin/bash

# EC2 Docker Setup Script
# Run this on your EC2 instance

set -e

echo "========================================="
echo "EC2 Docker Setup - Debt Collection API"
echo "========================================="
echo ""

# Update system
echo "1. Updating system packages..."
sudo apt-get update
sudo apt-get upgrade -y

# Install Docker
echo "2. Installing Docker..."
sudo apt-get install -y ca-certificates curl gnupg lsb-release

# Add Docker's official GPG key
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Set up Docker repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add current user to docker group
echo "3. Configuring Docker permissions..."
sudo usermod -aG docker $USER

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

echo ""
echo "========================================="
echo "✓ Docker Setup Complete!"
echo "========================================="
echo ""
echo "IMPORTANT: Log out and log back in for Docker permissions to take effect"
echo ""
echo "Next steps:"
echo "1. Log out: exit"
echo "2. Log back in via SSH"
echo "3. Run: ./ec2-docker-deploy.sh"
echo ""
