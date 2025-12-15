# CORS Fix Guide for EC2 Docker Deployment

## Problem
When frontend and backend are deployed as separate Docker containers on the same EC2 instance, CORS (Cross-Origin Resource Sharing) errors occur when the frontend tries to make API requests to the backend.

## Solution Applied

### 1. Added CORS Middleware to FastAPI

The backend now includes CORS middleware that allows cross-origin requests:

```python
from fastapi.middleware.cors import CORSMiddleware

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configurable via CORS_ORIGINS env variable
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

### 2. Configuration Options

You can configure CORS origins via the `CORS_ORIGINS` environment variable in your `.env` file:

**Option A: Allow All Origins (Development/Testing)**
```bash
CORS_ORIGINS=*
```

**Option B: Specific Origins (Production - Recommended)**
```bash
# Single origin
CORS_ORIGINS=https://your-frontend-domain.com

# Multiple origins (comma-separated)
CORS_ORIGINS=http://localhost:3000,https://your-frontend-domain.com,http://your-ec2-ip
```

## Deployment Steps

### Step 1: Update Your .env File on EC2

SSH into your EC2 instance and add the CORS configuration:

```bash
ssh -i your-key.pem ec2-user@your-ec2-ip
cd /path/to/your/backend
nano .env
```

Add this line:
```bash
CORS_ORIGINS=*
```

Or for production with specific frontend URL:
```bash
CORS_ORIGINS=http://your-ec2-ip:3000,http://your-frontend-domain.com
```

### Step 2: Rebuild and Restart Docker Containers

```bash
# Stop existing containers
docker-compose -f docker-compose.prod.yml down

# Rebuild the image with updated code
docker-compose -f docker-compose.prod.yml build --no-cache

# Start containers
docker-compose -f docker-compose.prod.yml up -d

# Check logs
docker-compose -f docker-compose.prod.yml logs -f
```

### Step 3: Verify CORS Headers

Test that CORS headers are being sent:

```bash
curl -I -X OPTIONS http://your-ec2-ip/api/cases \
  -H "Origin: http://your-frontend-domain.com" \
  -H "Access-Control-Request-Method: GET"
```

You should see headers like:
```
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: *
Access-Control-Allow-Headers: *
```

## Common Scenarios

### Scenario 1: Both Containers on Same EC2 Instance

If your frontend is at `http://your-ec2-ip:3000` and backend at `http://your-ec2-ip:80`:

```bash
CORS_ORIGINS=http://your-ec2-ip:3000
```

### Scenario 2: Frontend on Different Domain

If your frontend is at `https://app.yourdomain.com` and backend at `https://api.yourdomain.com`:

```bash
CORS_ORIGINS=https://app.yourdomain.com
```

### Scenario 3: Multiple Environments

```bash
CORS_ORIGINS=http://localhost:3000,http://your-ec2-ip:3000,https://app.yourdomain.com
```

## Troubleshooting

### Issue: Still Getting CORS Errors

1. **Check if containers restarted properly:**
   ```bash
   docker ps
   docker-compose -f docker-compose.prod.yml logs api
   ```

2. **Verify environment variable is loaded:**
   ```bash
   docker exec debt-collection-api env | grep CORS
   ```

3. **Check browser console for exact error:**
   - Open browser DevTools (F12)
   - Look at Network tab
   - Check the failed request headers

4. **Verify the Origin header:**
   The browser sends an `Origin` header with requests. Make sure it matches your CORS_ORIGINS setting.

### Issue: Preflight Requests Failing

CORS preflight requests are OPTIONS requests sent before actual requests. Ensure:

1. Your API responds to OPTIONS requests
2. The response includes proper CORS headers
3. No authentication is required for OPTIONS requests

### Issue: Credentials Not Working

If you're sending cookies or authentication headers:

1. Frontend must set `credentials: 'include'`:
   ```javascript
   fetch('http://api-url', {
     credentials: 'include',
     // ...
   })
   ```

2. Backend must not use `allow_origins=["*"]` with `allow_credentials=True`. Use specific origins instead:
   ```bash
   CORS_ORIGINS=http://your-frontend-domain.com
   ```

## Security Best Practices

### Development
```bash
CORS_ORIGINS=*
```
✅ Quick testing
❌ Not secure for production

### Production
```bash
CORS_ORIGINS=https://your-actual-frontend-domain.com
```
✅ Secure
✅ Only allows requests from your frontend
❌ Requires updating when frontend URL changes

## Quick Fix Commands

```bash
# SSH to EC2
ssh -i your-key.pem ec2-user@your-ec2-ip

# Navigate to project
cd /path/to/backend

# Add CORS_ORIGINS to .env
echo "CORS_ORIGINS=*" >> .env

# Restart containers
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml up -d

# Check logs
docker-compose -f docker-compose.prod.yml logs -f api
```

## Testing CORS

### From Browser Console
```javascript
fetch('http://your-backend-url/api/cases')
  .then(response => response.json())
  .then(data => console.log(data))
  .catch(error => console.error('CORS Error:', error));
```

### From Command Line
```bash
curl -X GET http://your-backend-url/api/cases \
  -H "Origin: http://your-frontend-url" \
  -v
```

Look for these headers in the response:
- `Access-Control-Allow-Origin`
- `Access-Control-Allow-Methods`
- `Access-Control-Allow-Headers`

## Additional Notes

- CORS is a browser security feature. API calls from server-side code (Node.js, Python, etc.) don't have CORS restrictions.
- If using a reverse proxy (nginx, Apache), ensure it's not stripping CORS headers.
- For WebSocket connections, additional CORS configuration may be needed.

## Need More Help?

If CORS errors persist:
1. Share the exact error message from browser console
2. Share your frontend URL and backend URL
3. Share the Network tab details of the failed request
4. Check if you're using a reverse proxy or load balancer
