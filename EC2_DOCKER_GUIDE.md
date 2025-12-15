# EC2 Docker Deployment Guide

Simple guide to deploy the Debt Collection API on EC2 using Docker.

## Prerequisites

- EC2 instance running Ubuntu 22.04
- SSH access to the instance
- Project cloned on EC2

## Quick Start (3 Steps)

### Step 1: Setup Docker on EC2

SSH into your EC2 instance and run:

```bash
cd /path/to/your/project
chmod +x ec2-docker-setup.sh
./ec2-docker-setup.sh
```

**Important:** After setup completes, log out and log back in:
```bash
exit
# Then SSH back in
ssh -i your-key.pem ubuntu@YOUR_EC2_IP
```

### Step 2: Configure Environment

```bash
cd /path/to/your/project
nano .env
```

Update these values:
```bash
# LLM Configuration
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0

# AWS Configuration (leave empty if using IAM role)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
AWS_REGION=eu-central-1
S3_BUCKET_NAME=your-bucket-name

# DynamoDB Configuration
DYNAMODB_TABLE=debt-letters
DYNAMODB_CASE_TABLE=debt-cases
USE_LOCAL_DYNAMODB=false

# Application Settings
APP_ENV=production
DEBUG=False
```

Save and exit (Ctrl+X, then Y, then Enter)

### Step 3: Deploy

```bash
chmod +x ec2-docker-deploy.sh
./ec2-docker-deploy.sh
```

That's it! Your API is now running at `http://YOUR_EC2_IP`

## Management Commands

### View Logs
```bash
docker compose -f docker-compose.prod.yml logs -f
```

### Restart Application
```bash
docker compose -f docker-compose.prod.yml restart
```

### Stop Application
```bash
docker compose -f docker-compose.prod.yml down
```

### Start Application
```bash
docker compose -f docker-compose.prod.yml up -d
```

### Check Status
```bash
docker compose -f docker-compose.prod.yml ps
```

### Update Application

```bash
# Pull latest code
git pull origin main

# Rebuild and restart
docker compose -f docker-compose.prod.yml down
docker compose -f docker-compose.prod.yml build
docker compose -f docker-compose.prod.yml up -d
```

## Testing Your API

```bash
# Get your EC2 public IP
curl http://169.254.169.254/latest/meta-data/public-ipv4

# Test health endpoint
curl http://YOUR_EC2_IP/health

# Access API documentation
# Open in browser: http://YOUR_EC2_IP/docs
```

## Troubleshooting

### Container Won't Start

```bash
# Check logs
docker compose -f docker-compose.prod.yml logs

# Check if port 80 is available
sudo netstat -tulpn | grep :80
```

### Permission Denied (Docker)

```bash
# Add user to docker group
sudo usermod -aG docker $USER

# Log out and log back in
exit
```

### AWS Credentials Issues

If using IAM role (recommended):
1. Attach IAM role to EC2 instance with these policies:
   - AmazonS3FullAccess
   - AmazonDynamoDBFullAccess
   - AmazonBedrockFullAccess

2. Remove AWS credentials from .env:
```bash
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
```

### Check Container Health

```bash
# View container details
docker inspect debt-collection-api

# Execute commands inside container
docker exec -it debt-collection-api bash

# Test from inside container
docker exec -it debt-collection-api curl http://localhost:8000/health
```

## Security Best Practices

### 1. Use IAM Role Instead of Access Keys

Attach an IAM role to your EC2 instance:
```bash
# Via AWS Console:
# EC2 → Instances → Select Instance → Actions → Security → Modify IAM Role
```

### 2. Configure Security Group

Allow only necessary ports:
- Port 22 (SSH) - Your IP only
- Port 80 (HTTP) - 0.0.0.0/0
- Port 443 (HTTPS) - 0.0.0.0/0 (if using SSL)

### 3. Enable HTTPS (Optional)

Install Nginx as reverse proxy with SSL:

```bash
# Install Nginx
sudo apt-get install -y nginx certbot python3-certbot-nginx

# Configure Nginx
sudo nano /etc/nginx/sites-available/default
```

Add this configuration:
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

```bash
# Test and reload Nginx
sudo nginx -t
sudo systemctl reload nginx

# Get SSL certificate
sudo certbot --nginx -d your-domain.com
```

Then update docker-compose.prod.yml to use port 8000 instead of 80:
```yaml
ports:
  - "8000:8000"
```

## Monitoring

### View Real-time Logs
```bash
docker compose -f docker-compose.prod.yml logs -f
```

### Check Resource Usage
```bash
docker stats debt-collection-api
```

### System Resources
```bash
# CPU and Memory
htop

# Disk usage
df -h

# Docker disk usage
docker system df
```

## Backup and Cleanup

### Backup Configuration
```bash
# Backup .env
cp .env .env.backup

# Export Docker image
docker save debt-collection-api:latest | gzip > backup.tar.gz
```

### Clean Up Docker
```bash
# Remove unused images
docker image prune -a

# Remove unused volumes
docker volume prune

# Full cleanup
docker system prune -a
```

## Auto-Start on Reboot

Docker containers with `restart: unless-stopped` will automatically start on reboot.

To verify:
```bash
# Reboot EC2
sudo reboot

# After reboot, check if container is running
docker ps
```

## Cost Optimization

### Instance Recommendations
- **Development/Testing:** t3.small ($15/month)
- **Production:** t3.medium ($30/month)
- **High Traffic:** t3.large ($60/month)

### Stop Instance When Not Needed
```bash
# Via AWS CLI
aws ec2 stop-instances --instance-ids i-1234567890abcdef0
```

## Advantages of Docker Deployment

✅ **Simple Setup** - Just 3 commands to deploy
✅ **Consistent Environment** - Same container everywhere
✅ **Easy Updates** - Rebuild and restart
✅ **Isolated** - No conflicts with system packages
✅ **Portable** - Move to any Docker host
✅ **Auto-restart** - Survives crashes and reboots

## Next Steps

1. ✅ Deploy application with Docker
2. 🔒 Set up HTTPS with Let's Encrypt
3. 📊 Configure CloudWatch monitoring
4. 🔄 Set up CI/CD with GitHub Actions
5. 🔐 Add authentication to API endpoints
6. 📈 Configure auto-scaling (optional)

## Support

For issues:
- Check logs: `docker compose -f docker-compose.prod.yml logs -f`
- Verify AWS access: `docker exec -it debt-collection-api aws sts get-caller-identity`
- Test locally: `docker exec -it debt-collection-api curl http://localhost:8000/health`
