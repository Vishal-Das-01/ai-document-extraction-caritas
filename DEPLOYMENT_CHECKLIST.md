# Deployment Checklist

## Pre-Deployment

### Environment Setup
- [ ] Copy `.env.example` to `.env`
- [ ] Set `LLM_PROVIDER=bedrock`
- [ ] Configure Bedrock model ID (`BEDROCK_MODEL_ID`)
- [ ] Configure AWS credentials (or use IAM role - recommended)
- [ ] Set AWS region (`AWS_REGION`)
- [ ] Create S3 bucket and set `S3_BUCKET_NAME`
- [ ] Set DynamoDB table names (`DYNAMODB_TABLE`, `DYNAMODB_CASE_TABLE`)
- [ ] Set `APP_ENV=production`
- [ ] Set `DEBUG=False`

### System Dependencies
- [ ] Install Python 3.11+
- [ ] Install Tesseract OCR with German language pack
- [ ] Install Poppler (for pdf2image)
- [ ] Install Docker & Docker Compose (if using containers)
- [ ] Install AWS CLI for DynamoDB table management

### AWS S3 Setup
- [ ] Create S3 bucket
- [ ] Configure bucket permissions (private with IAM access)
- [ ] Set up IAM user with S3 access
- [ ] Test upload/download with credentials
- [ ] Configure CORS if needed for web UI

### DynamoDB Setup
- [ ] Create DynamoDB tables: `./create-dynamodb-tables.sh`
- [ ] Verify tables exist: `aws dynamodb list-tables`
- [ ] Check table status: `aws dynamodb describe-table --table-name debt-letters`
- [ ] Verify IAM permissions for DynamoDB access

### Code Verification
- [ ] Run diagnostics: Check all Python files for errors
- [ ] Test OCR with sample PDF
- [ ] Test Bedrock extraction with sample text
- [ ] Test S3 upload
- [ ] Test DynamoDB connection
- [ ] Run test script: `python test_api.py`

## Deployment

### Option 1: Docker Deployment (Recommended)

#### Build & Start
- [ ] Build Docker image: `docker-compose build`
- [ ] Start services: `docker-compose up -d`
- [ ] Check logs: `docker-compose logs -f api`
- [ ] Verify API is running: `curl http://localhost:8000/`

#### Health Checks
- [ ] API responds to health check
- [ ] DynamoDB connection successful
- [ ] S3 upload works
- [ ] OCR processes test PDF
- [ ] Bedrock extraction works

### Option 2: Local Deployment

#### Install & Run
- [ ] Install dependencies: `pip install -r requirements.txt`
- [ ] Create DynamoDB tables: `./create-dynamodb-tables.sh`
- [ ] Start API: `uvicorn app.main:app --host 0.0.0.0 --port 8000`
- [ ] Verify API is running

### Option 3: Cloud Deployment

#### AWS ECS/Fargate
- [ ] Create ECR repository
- [ ] Push Docker image to ECR
- [ ] Create ECS cluster
- [ ] Create task definition with IAM role
- [ ] Create service with load balancer
- [ ] Ensure DynamoDB tables exist
- [ ] Set environment variables in task definition
- [ ] Configure security groups
- [ ] Set up CloudWatch logging

#### Google Cloud Run
- [ ] Build container: `gcloud builds submit`
- [ ] Deploy to Cloud Run
- [ ] Configure AWS credentials for DynamoDB access
- [ ] Set environment variables
- [ ] Configure service account
- [ ] Set up Cloud Logging

#### Azure App Service
- [ ] Create App Service plan
- [ ] Deploy container
- [ ] Configure AWS credentials for DynamoDB access
- [ ] Set application settings (env vars)
- [ ] Configure Azure Blob Storage or use AWS S3
- [ ] Set up Application Insights

## Post-Deployment

### Verification
- [ ] Test health endpoint: `GET /`
- [ ] Upload test PDF: `POST /api/extract`
- [ ] List letters: `GET /api/letters`
- [ ] Export to Excel: `GET /api/cases/{id}/export/excel`
- [ ] Check interactive docs: `/docs`
- [ ] Verify S3 files are accessible
- [ ] Check DynamoDB records

### Performance Testing
- [ ] Test with digital PDF (should be fast)
- [ ] Test with scanned PDF (OCR fallback)
- [ ] Test with large PDF (multiple pages)
- [ ] Test concurrent uploads
- [ ] Monitor response times
- [ ] Check memory usage
- [ ] Monitor CPU usage

### Security Audit
- [ ] Verify no credentials in code
- [ ] Check environment variables are set (or IAM role configured)
- [ ] Verify S3 bucket is private
- [ ] Test file upload size limits
- [ ] Verify only PDFs are accepted
- [ ] Check DynamoDB encryption at rest is enabled
- [ ] Review API error messages (no sensitive data)
- [ ] Verify IAM permissions follow least privilege

### Monitoring Setup
- [ ] Set up logging (CloudWatch/Stackdriver/App Insights)
- [ ] Configure error alerts
- [ ] Set up uptime monitoring
- [ ] Monitor API response times
- [ ] Track Bedrock API usage/costs
- [ ] Monitor S3 storage usage
- [ ] Monitor DynamoDB read/write capacity and costs

### Documentation
- [ ] Update README with production URL
- [ ] Document deployment process
- [ ] Create runbook for common issues
- [ ] Document backup/restore procedures
- [ ] Create incident response plan

## Production Checklist

### Before Going Live
- [ ] Load test with expected traffic
- [ ] Test error handling and recovery
- [ ] Verify backup strategy
- [ ] Set up monitoring and alerts
- [ ] Document rollback procedure
- [ ] Train team on operations
- [ ] Prepare support documentation

### Day 1 Operations
- [ ] Monitor logs continuously
- [ ] Track error rates
- [ ] Monitor API performance
- [ ] Check LLM extraction accuracy
- [ ] Verify Excel exports are correct
- [ ] Collect user feedback
- [ ] Be ready for quick fixes

### Week 1 Operations
- [ ] Review all error logs
- [ ] Analyze performance metrics
- [ ] Gather user feedback
- [ ] Identify improvement areas
- [ ] Plan optimization work
- [ ] Update documentation based on learnings

## Rollback Plan

### If Issues Occur
1. [ ] Stop the service: `docker-compose down`
2. [ ] Check logs for errors
3. [ ] Revert to previous version if needed
4. [ ] Enable DynamoDB point-in-time recovery if needed
5. [ ] Notify users of downtime
6. [ ] Fix issues in development
7. [ ] Re-deploy with fixes

## Maintenance

### Regular Tasks
- [ ] Weekly: Review logs and errors
- [ ] Weekly: Check S3 storage usage
- [ ] Weekly: Monitor DynamoDB usage and costs
- [ ] Monthly: Update dependencies
- [ ] Monthly: Review Bedrock costs
- [ ] Monthly: Enable DynamoDB point-in-time recovery
- [ ] Quarterly: Security audit
- [ ] Quarterly: Performance optimization

### Updates
- [ ] Test updates in development first
- [ ] Enable DynamoDB point-in-time recovery if not already enabled
- [ ] Deploy new version
- [ ] Verify functionality
- [ ] Monitor for issues

## Troubleshooting

### Common Issues

#### API Not Starting
- Check environment variables
- Verify database connection
- Check port availability
- Review logs for errors

#### OCR Failing
- Verify Tesseract is installed
- Check language pack (deu)
- Verify Poppler is installed
- Test with simple PDF first

#### Bedrock Extraction Errors
- Verify IAM permissions for Bedrock
- Check model availability in region
- Review Bedrock service quotas
- Review prompt in `llm_base.py`

#### S3 Upload Failing
- Verify AWS credentials
- Check bucket exists
- Verify IAM permissions
- Check network connectivity

#### DynamoDB Connection Issues
- Verify AWS credentials or IAM role
- Check DynamoDB tables exist
- Verify IAM permissions for DynamoDB
- Check AWS region configuration
- Test with: `aws dynamodb list-tables`

## Success Criteria

- [ ] API responds within 10 seconds for typical document
- [ ] Extraction accuracy > 95%
- [ ] Zero downtime during business hours
- [ ] All documents stored in S3
- [ ] Excel exports work correctly
- [ ] No data loss
- [ ] Logs are accessible and useful
- [ ] Team can operate and maintain system

---

**Deployment Date**: _____________
**Deployed By**: _____________
**Version**: 1.0.0
**Status**: ☐ Development ☐ Staging ☐ Production
