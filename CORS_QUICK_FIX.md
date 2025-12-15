# CORS Quick Fix - TL;DR

## What Changed
✅ Added CORS middleware to FastAPI backend
✅ Made CORS origins configurable via environment variable
✅ Created deployment scripts

## Quick Fix on EC2

### Option 1: Use the Script (Recommended)
```bash
# SSH to EC2
ssh -i your-key.pem ec2-user@your-ec2-ip

# Navigate to backend directory
cd /path/to/backend

# Pull latest changes
git pull

# Run the fix script
./fix-cors-and-redeploy.sh
```

### Option 2: Manual Steps
```bash
# SSH to EC2
ssh -i your-key.pem ec2-user@your-ec2-ip

# Navigate to backend directory
cd /path/to/backend

# Pull latest changes
git pull

# Add CORS config to .env
echo "CORS_ORIGINS=*" >> .env

# Restart containers
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml build --no-cache
docker-compose -f docker-compose.prod.yml up -d
```

## Configuration

### Development (Allow All)
```bash
CORS_ORIGINS=*
```

### Production (Specific Origins)
```bash
# Single origin
CORS_ORIGINS=https://your-frontend.com

# Multiple origins
CORS_ORIGINS=http://your-ec2-ip:3000,https://your-frontend.com
```

## Test It Works

### From Browser Console
```javascript
fetch('http://your-backend-url/api/cases')
  .then(r => r.json())
  .then(d => console.log('Success:', d))
  .catch(e => console.error('Error:', e));
```

### From Command Line
```bash
curl -I http://your-backend-url/api/cases \
  -H "Origin: http://your-frontend-url"
```

Look for: `Access-Control-Allow-Origin: *`

## Still Not Working?

1. Check container logs:
   ```bash
   docker-compose -f docker-compose.prod.yml logs -f api
   ```

2. Verify environment variable:
   ```bash
   docker exec debt-collection-api env | grep CORS
   ```

3. Check browser DevTools Network tab for exact error

4. Ensure containers restarted:
   ```bash
   docker ps
   ```

## Files Modified
- `app/main.py` - Added CORS middleware
- `app/config.py` - Added CORS_ORIGINS setting
- `.env.example` - Added CORS_ORIGINS example
- `CORS_FIX_GUIDE.md` - Detailed guide
- `fix-cors-and-redeploy.sh` - Automated deployment script

## Need Help?
See `CORS_FIX_GUIDE.md` for detailed troubleshooting.
