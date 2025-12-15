# S3 Presigned URLs for PDF Access

## Overview

The API now automatically generates **presigned URLs** for all PDF documents stored in S3. This provides secure, temporary access to PDFs without making the S3 bucket public.

## What Changed

### Before
- PDFs were accessed via public S3 URLs
- Required S3 bucket to be publicly accessible
- Security risk: anyone with the URL could access PDFs

### After
- PDFs are accessed via presigned URLs
- S3 bucket can remain private
- URLs expire after 7 days (configurable)
- More secure and compliant with data privacy requirements

## How It Works

### 1. Upload Process
When a PDF is uploaded:
```python
# Upload to S3 and get presigned URL
s3_key, presigned_url = storage_service.upload_file(file, filename)

# presigned_url is valid for 7 days
# Example: https://bucket.s3.region.amazonaws.com/key?X-Amz-Algorithm=...&X-Amz-Expires=604800
```

### 2. Retrieval Process
When letters are retrieved from DynamoDB:
```python
# Presigned URLs are automatically regenerated
letter = dynamodb_service.get_letter(letter_id)
# letter['pdf_link'] contains a fresh presigned URL
```

### 3. URL Expiration
- **Default expiration**: 7 days (604,800 seconds)
- URLs are regenerated on every API call
- Frontend always gets fresh, valid URLs

## API Response Format

All endpoints that return letter data now include presigned URLs:

```json
{
  "id": "20241124123456789",
  "pdf_s3_key": "debt-letters/uuid/document.pdf",
  "pdf_link": "https://bucket.s3.region.amazonaws.com/debt-letters/uuid/document.pdf?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=...&X-Amz-Date=...&X-Amz-Expires=604800&X-Amz-SignedHeaders=host&X-Amz-Signature=...",
  "amount": 1500.00,
  ...
}
```

## Affected Endpoints

All endpoints that return letter data now include presigned URLs:

### 1. Extract Document
```bash
POST /api/extract
```
Returns presigned URL in response

### 2. List Letters
```bash
GET /api/letters
```
Each letter includes a fresh presigned URL

### 3. Get Letter
```bash
GET /api/letters/{letter_id}
```
Returns letter with presigned URL

### 4. Get Case Letters
```bash
GET /api/cases/{case_id}/letters
```
All letters include presigned URLs

### 5. Update Letter
```bash
PUT /api/cases/{case_id}/letters/{letter_id}
```
Updated letter includes presigned URL

### 6. Export Case Data
```bash
GET /api/cases/{case_id}/export/csv
GET /api/cases/{case_id}/export/excel
```
Exported data includes presigned URLs

## Frontend Integration

### Display PDF in Browser
```javascript
// Get letter data from API
const response = await fetch('http://your-backend/api/letters/123');
const letter = await response.json();

// Use the presigned URL directly
window.open(letter.data.pdf_link, '_blank');
```

### Embed PDF in iframe
```html
<iframe 
  src="{{ letter.pdf_link }}" 
  width="100%" 
  height="600px"
  title="PDF Document">
</iframe>
```

### Download PDF
```javascript
// Download PDF using presigned URL
const downloadPdf = async (pdfLink, filename) => {
  const response = await fetch(pdfLink);
  const blob = await response.blob();
  const url = window.URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  a.click();
  window.URL.revokeObjectURL(url);
};

// Usage
downloadPdf(letter.pdf_link, 'document.pdf');
```

## Configuration

### Change URL Expiration Time

In `app/services/storage.py`:

```python
# Default: 7 days (604800 seconds)
presigned_url = self.get_file_url(s3_key, expiration=604800)

# 1 hour
presigned_url = self.get_file_url(s3_key, expiration=3600)

# 24 hours
presigned_url = self.get_file_url(s3_key, expiration=86400)

# 30 days
presigned_url = self.get_file_url(s3_key, expiration=2592000)
```

### Environment Variables

No additional environment variables needed. Uses existing AWS credentials:

```bash
AWS_ACCESS_KEY_ID=your_key
AWS_SECRET_ACCESS_KEY=your_secret
AWS_SESSION_TOKEN=your_token  # Optional
AWS_REGION=eu-central-1
S3_BUCKET_NAME=your-bucket
```

## S3 Bucket Configuration

### Bucket Permissions

Your S3 bucket can now be **private**. No public access needed!

**Recommended bucket policy:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-bucket/*",
      "Condition": {
        "StringNotEquals": {
          "aws:PrincipalAccount": "your-account-id"
        }
      }
    }
  ]
}
```

### IAM Permissions Required

Your IAM user/role needs these permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject"
      ],
      "Resource": "arn:aws:s3:::your-bucket/*"
    }
  ]
}
```

## Security Benefits

### 1. Private Bucket
- S3 bucket doesn't need to be public
- Reduces attack surface
- Better compliance with data privacy regulations

### 2. Temporary Access
- URLs expire after 7 days
- Old URLs become invalid automatically
- Reduces risk of unauthorized access

### 3. Audit Trail
- All access goes through AWS CloudTrail
- Can track who accessed which documents
- Better for compliance and auditing

### 4. No Credential Exposure
- Frontend never needs AWS credentials
- Backend generates URLs on-demand
- Credentials stay server-side

## Troubleshooting

### Issue: "Access Denied" when opening PDF

**Cause**: Presigned URL expired or IAM permissions insufficient

**Solution**:
1. Refresh the letter data to get a new presigned URL
2. Check IAM permissions include `s3:GetObject`
3. Verify AWS credentials are valid

### Issue: URLs not working after 7 days

**Cause**: Presigned URLs expired

**Solution**: This is expected behavior. URLs are regenerated on every API call, so:
1. Fetch fresh letter data from API
2. Use the new `pdf_link` value
3. Consider caching PDFs client-side if needed

### Issue: CORS errors when accessing PDF

**Cause**: S3 bucket CORS not configured

**Solution**: Add CORS configuration to S3 bucket:
```json
[
  {
    "AllowedHeaders": ["*"],
    "AllowedMethods": ["GET", "HEAD"],
    "AllowedOrigins": ["http://your-frontend-domain.com"],
    "ExposeHeaders": ["ETag"],
    "MaxAgeSeconds": 3000
  }
]
```

## Testing

### Test Presigned URL Generation

```bash
# Get a letter
curl http://your-backend/api/letters/123

# Response includes presigned URL
{
  "success": true,
  "data": {
    "id": "123",
    "pdf_link": "https://bucket.s3.region.amazonaws.com/...?X-Amz-..."
  }
}

# Test the presigned URL
curl -I "https://bucket.s3.region.amazonaws.com/...?X-Amz-..."
# Should return 200 OK
```

### Test URL Expiration

```python
# Generate short-lived URL for testing
from app.services.storage import storage_service

# 1 minute expiration
url = storage_service.get_file_url('your-s3-key', expiration=60)
print(url)

# Wait 2 minutes, then try accessing - should fail
```

## Migration Notes

### Existing Data

If you have existing letters in DynamoDB with old public URLs:
- No migration needed!
- Presigned URLs are generated on-the-fly when letters are retrieved
- Old `pdf_link` values are replaced with fresh presigned URLs

### Backward Compatibility

- `pdf_s3_key` field is preserved (needed for presigned URL generation)
- `pdf_link` field is updated with presigned URL
- API response format unchanged
- Frontend code doesn't need updates (URLs work the same way)

## Best Practices

### 1. Don't Cache Presigned URLs Long-Term
```javascript
// ❌ Bad: Storing presigned URL for days
localStorage.setItem('pdfUrl', letter.pdf_link);

// ✅ Good: Fetch fresh data when needed
const letter = await fetchLetter(letterId);
window.open(letter.pdf_link);
```

### 2. Handle Expired URLs Gracefully
```javascript
const openPdf = async (letterId) => {
  try {
    // Always fetch fresh data
    const letter = await fetchLetter(letterId);
    window.open(letter.pdf_link);
  } catch (error) {
    console.error('Failed to open PDF:', error);
    alert('Unable to open PDF. Please try again.');
  }
};
```

### 3. Consider PDF Caching for Offline Access
```javascript
// Cache the PDF blob, not the URL
const cachePdf = async (pdfLink) => {
  const response = await fetch(pdfLink);
  const blob = await response.blob();
  // Store blob in IndexedDB for offline access
  await storePdfInIndexedDB(blob);
};
```

## Performance Considerations

- Presigned URL generation is fast (~1-5ms per URL)
- No significant performance impact on API responses
- URLs are generated on-demand, not stored in database
- Consider implementing response caching if needed

## Summary

✅ **More Secure**: Private S3 bucket, temporary access
✅ **No Frontend Changes**: URLs work the same way
✅ **Automatic**: Presigned URLs generated on every API call
✅ **Compliant**: Better data privacy and access control
✅ **Flexible**: Configurable expiration times

All PDF links returned by the API are now presigned URLs that expire after 7 days. The frontend can use these URLs directly without any changes!
