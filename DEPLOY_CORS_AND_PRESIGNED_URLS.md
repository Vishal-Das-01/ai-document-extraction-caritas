# Deploy CORS Fix and Presigned URLs to EC2

## Quick Deployment Steps

### 1. SSH to EC2
```bash
ssh -i your-key.pem ec2-user@63.180.42.69
```

### 2. Navigate to Backend Directory
```bash
cd /path/to/aws-hackton-caritas-backend
```

### 3. Pull Latest Changes
```bash
git pull origin feature/document-extraction-api
```

### 4. Update .env File
```bash
nano .env
```

Add this line (or update if exists):
```bash
CORS_ORIGINS=http://63.180.42.69:3000
```

Save and exit (Ctrl+X, then Y, then Enter)

### 5. Rebuild and Restart Docker Containers
```bash
# Stop containers
docker-compose -f docker-compose.prod.yml down

# Rebuild with new code
docker-compose -f docker-compose.prod.yml build --no-cache

# Start containers
docker-compose -f docker-compose.prod.yml up -d
```

### 6. Verify Deployment
```bash
# Check container is running
docker ps | grep debt-collection-api

# Check logs
docker-compose -f docker-compose.prod.yml logs -f api
```

### 7. Test CORS
```bash
# Test CORS headers
curl -i 'http://63.180.42.69/api/cases' \
  -H 'Origin: http://63.180.42.69:3000'
```

Look for these headers in response:
```
access-control-allow-origin: http://63.180.42.69:3000
access-control-allow-credentials: true
```

### 8. Test Presigned URLs
```bash
# Get a letter
curl http://63.180.42.69/api/letters | jq '.data[0].pdf_link'

# Should return a presigned URL like:
# "https://bucket.s3.region.amazonaws.com/...?X-Amz-Algorithm=..."
```

## What Changed

### ✅ CORS Support
- Backend now sends proper CORS headers
- Frontend at `http://63.180.42.69:3000` can access backend
- Configurable via `CORS_ORIGINS` environment variable

### ✅ Presigned URLs
- All PDF links are now presigned URLs
- URLs expire after 7 days
- S3 bucket can remain private
- More secure access to PDFs

## Frontend Testing

From your browser console (F12):

```javascript
// Test CORS
fetch('http://63.180.42.69/api/cases')
  .then(r => r.json())
  .then(d => console.log('✅ CORS working:', d))
  .catch(e => console.error('❌ CORS error:', e));

// Test presigned URL
fetch('http://63.180.42.69/api/letters')
  .then(r => r.json())
  .then(d => {
    console.log('PDF Link:', d.data[0].pdf_link);
    // Open PDF in new tab
    window.open(d.data[0].pdf_link, '_blank');
  });
```

## Troubleshooting

### Still Getting CORS Errors?

Run the diagnostic script:
```bash
./diagnose-cors-ec2.sh
```

This will check:
- ✅ CORS_ORIGINS in .env
- ✅ Container environment variables
- ✅ CORS headers in responses
- ✅ Container status and logs

### Presigned URLs Not Working?

Check:
1. AWS credentials are valid in .env
2. IAM permissions include `s3:GetObject`
3. S3 bucket name is correct
4. Container has been rebuilt with new code

### Container Not Starting?

```bash
# Check logs for errors
docker-compose -f docker-compose.prod.yml logs api

# Common issues:
# - Missing environment variables
# - AWS credentials expired
# - Port 80 already in use
```

## One-Line Deployment

If you're confident, use this one-liner:

```bash
cd /path/to/aws-hackton-caritas-backend && \
git pull origin feature/document-extraction-api && \
echo "CORS_ORIGINS=http://63.180.42.69:3000" >> .env && \
docker-compose -f docker-compose.prod.yml down && \
docker-compose -f docker-compose.prod.yml build --no-cache && \
docker-compose -f docker-compose.prod.yml up -d && \
docker-compose -f docker-compose.prod.yml logs --tail=20 api
```

## Expected Results

After deployment:

✅ Frontend can make API requests without CORS errors
✅ All PDF links are presigned URLs
✅ PDFs can be opened directly from frontend
✅ S3 bucket can remain private
✅ Better security and compliance

## Need Help?

See detailed documentation:
- `CORS_FIX_GUIDE.md` - CORS troubleshooting
- `CORS_QUICK_FIX.md` - Quick CORS reference
- `S3_PRESIGNED_URLS.md` - Presigned URLs documentation
