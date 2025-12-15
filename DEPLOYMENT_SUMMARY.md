# Deployment Summary

## Current Architecture: Docker on AWS EC2

### Overview
The application is now deployed using Docker containers on AWS EC2, providing a simple, scalable, and secure deployment model.

### Key Components

**Infrastructure:**
- **EC2 Instance**: Ubuntu 22.04, t3.medium (2 vCPU, 4GB RAM)
- **Region**: eu-central-1 (Frankfurt)
- **Docker**: Containerized FastAPI application
- **Port**: 80 (HTTP)

**AWS Services:**
- **S3**: PDF document storage (`aws-hackton-caritas` bucket)
- **DynamoDB**: Two tables (`debt-letters`, `debt-cases`)
- **Bedrock**: Amazon Nova Pro v1 for AI extraction
- **IAM Role**: Provides AWS credentials automatically

### Deployment Process

**One-time setup:**
```bash
./ec2-docker-setup.sh  # Installs Docker
# Log out and log back in
```

**Deploy/Update:**
```bash
./ec2-docker-deploy.sh  # Builds and starts container
```

**That's it!** Application runs on `http://YOUR_EC2_IP`

### Security Model

✅ **IAM Role**: EC2 instance role provides AWS credentials
✅ **No Secrets**: No hardcoded credentials in code or .env
✅ **Auto-Rotation**: Temporary credentials refresh automatically
✅ **Isolated**: Application runs in Docker container
✅ **Minimal Permissions**: IAM role has only necessary permissions

### Configuration (.env on EC2)

```bash
# LLM Configuration
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0

# AWS Configuration - Empty when using IAM role
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
AWS_REGION=eu-central-1
S3_BUCKET_NAME=aws-hackton-caritas

# DynamoDB Configuration
DYNAMODB_TABLE=debt-letters
DYNAMODB_CASE_TABLE=debt-cases
USE_LOCAL_DYNAMODB=false

# Application Settings
APP_ENV=production
DEBUG=False
```

### Management Commands

```bash
# View logs
docker compose -f docker-compose.prod.yml logs -f

# Restart application
docker compose -f docker-compose.prod.yml restart

# Stop application
docker compose -f docker-compose.prod.yml down

# Check status
docker compose -f docker-compose.prod.yml ps

# Update application
git pull
./ec2-docker-deploy.sh
```

### API Endpoints

**Document Processing:**
- `POST /api/extract` - Upload and extract PDF

**Case Management:**
- `POST /api/cases` - Create case
- `GET /api/cases` - List cases
- `GET /api/cases/{id}` - Get case details
- `GET /api/cases/{id}/letters` - Get case letters
- `PUT /api/cases/{id}` - Update case
- `DELETE /api/cases/{id}` - Delete case

**Letter Management:**
- `GET /api/letters` - List all letters
- `GET /api/letters/{id}` - Get letter details
- `PUT /api/cases/{case_id}/letters/{letter_id}` - Update letter

**Export:**
- `GET /api/cases/{id}/export/csv` - Export to CSV
- `GET /api/cases/{id}/export/excel` - Export to Excel

**Utility:**
- `GET /health` - Health check
- `GET /docs` - API documentation

### Files Removed (Cleanup)

**Lambda deployment (no longer used):**
- `lambda_handler.py`
- `lambda_handlers.py`
- `requirements-lambda.txt`
- `deploy-lambda.sh`
- `template.yaml`
- `template-complete.yaml`
- `samconfig.toml`
- `LAMBDA_DEPLOYMENT.md`
- `LAMBDA_DEPLOYMENT_GUIDE.md`
- `LAMBDA_QUICK_START.md`

**Non-Docker EC2 deployment (replaced with Docker):**
- `ec2-setup.sh`
- `ec2-deploy.sh`
- `ec2-quick-deploy.sh`
- `EC2_DEPLOYMENT.md`

### Current Deployment Files

**Docker deployment:**
- `Dockerfile` - Container image definition
- `docker-compose.prod.yml` - Production configuration
- `ec2-docker-setup.sh` - Docker installation script
- `ec2-docker-deploy.sh` - Deployment script
- `test-docker-local.sh` - Local testing script

**Configuration:**
- `.env.example` - Environment template
- `.env.ec2` - EC2 with IAM role template
- `requirements.txt` - Python dependencies

**Documentation:**
- `README.md` - Main documentation
- `ARCHITECTURE.md` - System architecture
- `EC2_DOCKER_GUIDE.md` - Deployment guide
- `EC2_IAM_SETUP.md` - IAM role setup
- `CASE_MANAGEMENT.md` - Case management API
- `CHANGELOG.md` - Change history

### Why Docker on EC2?

**Advantages over Lambda:**
- ✅ No timeout limits (Lambda has 15-minute limit)
- ✅ Better for long-running OCR/LLM tasks
- ✅ No cold starts
- ✅ Simpler debugging
- ✅ More control over environment

**Advantages over bare EC2:**
- ✅ Consistent environment
- ✅ Easy updates (rebuild container)
- ✅ Isolated dependencies
- ✅ Portable (can move to ECS/Fargate later)
- ✅ Simple deployment (one command)

**Advantages over ECS/Fargate:**
- ✅ Lower cost for single instance
- ✅ Simpler setup
- ✅ Direct SSH access for debugging
- ✅ No orchestration complexity

### Cost Estimate

**EC2 Instance (t3.medium):**
- On-Demand: ~$30/month
- Reserved (1-year): ~$20/month

**DynamoDB:**
- Pay-per-request: ~$1-5/month (low traffic)

**S3:**
- Storage: ~$0.50/month (for PDFs)

**Bedrock:**
- Pay-per-use: Varies by usage

**Total: ~$35-40/month** for low-medium traffic

### Monitoring

**Check application health:**
```bash
curl http://YOUR_EC2_IP/health
```

**View logs:**
```bash
docker compose -f docker-compose.prod.yml logs -f
```

**Check AWS access:**
```bash
docker exec -it debt-collection-api aws sts get-caller-identity
```

**System resources:**
```bash
docker stats debt-collection-api
```

### Troubleshooting

**Container won't start:**
```bash
docker compose -f docker-compose.prod.yml logs
```

**AWS credentials issues:**
```bash
# Check IAM role is attached
curl http://169.254.169.254/latest/meta-data/iam/info

# Test AWS access
docker exec -it debt-collection-api aws sts get-caller-identity
```

**Port 80 already in use:**
```bash
sudo netstat -tulpn | grep :80
# Stop conflicting service or change port in docker-compose.prod.yml
```

### Next Steps

1. ✅ **Deployed**: Docker on EC2
2. 🔒 **Security**: Set up HTTPS with Let's Encrypt
3. 📊 **Monitoring**: Configure CloudWatch
4. 🔄 **CI/CD**: Automate deployment with GitHub Actions
5. 🔐 **Authentication**: Add API authentication
6. 📈 **Scaling**: Consider ECS/Fargate for auto-scaling

### Documentation

- **[README.md](README.md)** - Quick start guide
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System architecture
- **[EC2_DOCKER_GUIDE.md](EC2_DOCKER_GUIDE.md)** - Deployment guide
- **[EC2_IAM_SETUP.md](EC2_IAM_SETUP.md)** - IAM role setup
- **[CASE_MANAGEMENT.md](CASE_MANAGEMENT.md)** - API documentation
- **[CHANGELOG.md](CHANGELOG.md)** - Version history

### Support

For issues or questions:
- Check logs: `docker compose -f docker-compose.prod.yml logs -f`
- Test health: `curl http://YOUR_EC2_IP/health`
- View docs: `http://YOUR_EC2_IP/docs`
