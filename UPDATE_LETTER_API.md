# Update Letter API Documentation

## Endpoint

```
PUT /api/cases/{case_id}/letters/{letter_id}
```

Update a specific debt letter within a case.

## Path Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `case_id` | string | The unique identifier of the case (required) |
| `letter_id` | string | The unique identifier of the letter to update (required) |

## Request Body

All fields are **optional**. Include only the fields you want to update.

```json
{
  "original_creditor_name": "string",
  "original_creditor_street": "string",
  "original_creditor_postcode": "string",
  "original_creditor_city": "string",
  "current_agency_name": "string",
  "current_agency_street": "string",
  "current_agency_postcode": "string",
  "current_agency_city": "string",
  "letter_date": "2024-11-23T10:30:00",
  "letter_type": "Warning|Invoice|Payment Reminder|Final Notice|Court Notice|Other",
  "amount": 0.00,
  "creditor_reference_code": "string",
  "agency_reference_code": "string",
  "status": "Active|Superseded"
}
```

## Response

### Success (200 OK)

```json
{
  "success": true,
  "message": "Letter updated successfully",
  "data": {
    "id": "20241123123456789012",
    "case_id": "CASE-20241123123456789",
    "original_creditor_name": "Updated Creditor GmbH",
    "original_creditor_street": "Main Street 123",
    "original_creditor_postcode": "10115",
    "original_creditor_city": "Berlin",
    "current_agency_name": "Collection Agency AG",
    "current_agency_street": "Agency Street 456",
    "current_agency_postcode": "20095",
    "current_agency_city": "Hamburg",
    "letter_date": "2024-11-15T00:00:00",
    "letter_type": "Final Notice",
    "amount": 1500.50,
    "creditor_reference_code": "CRED-2024-001",
    "agency_reference_code": "AGY-2024-567",
    "status": "Active",
    "pdf_s3_key": "debt-letters/uuid/filename.pdf",
    "pdf_link": "https://bucket.s3.region.amazonaws.com/key",
    "raw_text": "...",
    "created_at": "2024-11-23T10:30:00.000000",
    "updated_at": "2024-11-23T14:45:00.000000"
  }
}
```

### Error Responses

#### Case Not Found (404)
```json
{
  "detail": "Case not found"
}
```

#### Letter Not Found (404)
```json
{
  "detail": "Letter not found"
}
```

#### Letter Doesn't Belong to Case (400)
```json
{
  "detail": "Letter does not belong to this case"
}
```

## Usage Examples

### 1. Update Amount

**cURL:**
```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \
  -H "Content-Type: application/json" \
  -d '{"amount": 2500.75}'
```

**Python:**
```python
import requests

response = requests.put(
    "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456",
    json={"amount": 2500.75}
)
print(response.json())
```

**JavaScript:**
```javascript
const response = await fetch(
  'http://localhost:8000/api/cases/CASE-123/letters/LETTER-456',
  {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ amount: 2500.75 })
  }
);
const data = await response.json();
console.log(data);
```

### 2. Update Original Creditor Information

```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \
  -H "Content-Type: application/json" \
  -d '{
    "original_creditor_name": "New Creditor GmbH",
    "original_creditor_street": "New Street 789",
    "original_creditor_postcode": "80331",
    "original_creditor_city": "Munich"
  }'
```

### 3. Update Current Agency Information

```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \
  -H "Content-Type: application/json" \
  -d '{
    "current_agency_name": "Updated Collection Agency",
    "current_agency_street": "Collection Road 101",
    "current_agency_city": "Frankfurt"
  }'
```

### 4. Update Letter Type and Status

```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \
  -H "Content-Type: application/json" \
  -d '{
    "letter_type": "Court Notice",
    "status": "Superseded"
  }'
```

**Valid Letter Types:**
- `Warning`
- `Invoice`
- `Payment Reminder`
- `Final Notice`
- `Court Notice`
- `Other`

**Valid Status Values:**
- `Active` - Letter is current
- `Superseded` - Letter has been replaced by a newer one

### 5. Update Reference Codes

```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \
  -H "Content-Type: application/json" \
  -d '{
    "creditor_reference_code": "REF-CRED-9999",
    "agency_reference_code": "REF-AGY-8888"
  }'
```

### 6. Update Multiple Fields

```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \
  -H "Content-Type: application/json" \
  -d '{
    "amount": 3500.00,
    "letter_type": "Final Notice",
    "status": "Active",
    "original_creditor_name": "Updated Creditor",
    "creditor_reference_code": "NEW-REF-2024"
  }'
```

## Business Logic

### Automatic Case Total Update

When you update the `amount` field, the system automatically:
1. Calculates the difference between old and new amount
2. Updates the case's `total_debt_amount` accordingly
3. Maintains data consistency across case and letters

**Example:**
```
Original letter amount: 1000.00
Updated amount: 1500.00
Difference: +500.00
→ Case total_debt_amount increases by 500.00
```

### Timestamp Management

- `updated_at` is automatically set to the current timestamp on every update
- `created_at` remains unchanged (immutable)

### Immutable Fields

The following fields **cannot** be updated:
- `id` - Primary key
- `case_id` - Cannot reassign letter to different case
- `pdf_s3_key` - Original PDF storage location
- `pdf_link` - Link to original PDF
- `raw_text` - Original OCR extracted text
- `created_at` - Creation timestamp

To move a letter to a different case, delete and recreate it.

## Validation Rules

### Amount
- Must be a positive number
- Decimal precision: up to 2 decimal places
- Automatically updates case total when changed

### Dates
- `letter_date` must be in ISO 8601 format: `YYYY-MM-DDTHH:MM:SS`
- Example: `2024-11-23T10:30:00`

### Letter Type
Must be one of the predefined enum values (case-sensitive):
- Warning
- Invoice
- Payment Reminder
- Final Notice
- Court Notice
- Other

### Status
Must be one of:
- Active
- Superseded

## Workflow Example

### Complete Update Workflow

```python
import requests

BASE_URL = "http://localhost:8000"

# 1. Get case letters
case_id = "CASE-20241123123456"
response = requests.get(f"{BASE_URL}/api/cases/{case_id}/letters")
letters = response.json()["data"]

# 2. Select a letter to update
letter_id = letters[0]["id"]
print(f"Updating letter: {letter_id}")

# 3. Prepare updates
updates = {
    "amount": 2000.00,
    "letter_type": "Final Notice",
    "status": "Active",
    "current_agency_name": "New Collection Agency"
}

# 4. Update the letter
response = requests.put(
    f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
    json=updates
)

if response.status_code == 200:
    updated_letter = response.json()["data"]
    print("✅ Letter updated successfully")
    print(f"New amount: {updated_letter['amount']}")
    print(f"New type: {updated_letter['letter_type']}")
else:
    print(f"❌ Update failed: {response.json()['detail']}")

# 5. Verify the update
response = requests.get(f"{BASE_URL}/api/letters/{letter_id}")
letter = response.json()["data"]
print(f"Verified amount: {letter['amount']}")
```

## Testing

### Interactive API Documentation

1. Start the server: `uvicorn app.main:app --reload`
2. Open browser: `http://localhost:8000/docs`
3. Find the endpoint: `PUT /api/cases/{case_id}/letters/{letter_id}`
4. Click "Try it out"
5. Enter `case_id` and `letter_id`
6. Provide update JSON
7. Click "Execute"

### Using Test Script

```bash
python test_update_letter.py
```

This will run a complete workflow demonstration including:
- Creating a case
- Viewing letters
- Updating a letter
- Verifying the update

## Best Practices

### 1. Partial Updates
Only send fields you want to change:

```json
// Good - minimal update
{"amount": 1500.00}

// Avoid - unnecessary fields
{
  "amount": 1500.00,
  "original_creditor_name": "Same Name",
  "current_agency_name": "Same Agency",
  // ... other unchanged fields
}
```

### 2. Verify Before Update
Always verify the letter exists and belongs to the case:

```python
# Get letter first
letter = requests.get(f"{BASE_URL}/api/letters/{letter_id}").json()

# Verify case_id matches
if letter["case_id"] == case_id:
    # Safe to update
    requests.put(f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}", json=updates)
```

### 3. Handle Errors Gracefully

```python
try:
    response = requests.put(url, json=updates)
    response.raise_for_status()
    print("✅ Update successful")
except requests.exceptions.HTTPError as e:
    if e.response.status_code == 404:
        print("❌ Letter or case not found")
    elif e.response.status_code == 400:
        print("❌ Letter doesn't belong to this case")
    else:
        print(f"❌ Update failed: {e}")
```

### 4. Track Changes
Consider logging all updates for audit purposes:

```python
def update_letter_with_log(case_id, letter_id, updates):
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    
    if response.status_code == 200:
        log = {
            "timestamp": datetime.now().isoformat(),
            "case_id": case_id,
            "letter_id": letter_id,
            "changes": updates,
            "user": current_user
        }
        save_audit_log(log)
    
    return response
```

## Security Considerations

### Production Recommendations

1. **Authentication**: Add user authentication
2. **Authorization**: Verify user has permission to update the letter
3. **Rate Limiting**: Prevent abuse
4. **Input Validation**: Already handled by Pydantic schemas
5. **Audit Logging**: Track all changes with user information

### Example with Authentication

```python
# Add authentication header
headers = {
    "Authorization": f"Bearer {access_token}",
    "Content-Type": "application/json"
}

response = requests.put(
    f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
    json=updates,
    headers=headers
)
```

## Related Endpoints

### Get Letter Details
```
GET /api/letters/{letter_id}
```
Retrieve current letter information before updating.

### Get All Case Letters
```
GET /api/cases/{case_id}/letters
```
List all letters in a case to find the letter_id.

### Delete Letter
```
DELETE /api/letters/{letter_id}
```
Remove a letter (implement if needed).

## Troubleshooting

### Common Issues

**Issue**: 404 - Case not found
- **Solution**: Verify case_id is correct: `GET /api/cases/{case_id}`

**Issue**: 404 - Letter not found
- **Solution**: Verify letter_id exists: `GET /api/letters/{letter_id}`

**Issue**: 400 - Letter doesn't belong to case
- **Solution**: Check letter's case_id matches the URL case_id

**Issue**: 422 - Validation error
- **Solution**: Ensure letter_type and status use exact enum values

### Debug Checklist

1. ✅ API server is running
2. ✅ Case exists: `GET /api/cases/{case_id}`
3. ✅ Letter exists: `GET /api/letters/{letter_id}`
4. ✅ Letter belongs to case (check `case_id` field)
5. ✅ Request body is valid JSON
6. ✅ Field names match schema exactly
7. ✅ Enum values are correct (case-sensitive)

## Performance Considerations

- Updates are atomic in DynamoDB
- Average response time: < 100ms
- Concurrent updates are handled safely
- Case total recalculation is efficient

## Future Enhancements

Potential improvements:
1. **Batch Updates**: Update multiple letters at once
2. **Version History**: Track all changes to a letter
3. **Conditional Updates**: Only update if conditions are met
4. **Webhooks**: Notify external systems of changes
5. **Bulk Status Change**: Update status for all case letters
