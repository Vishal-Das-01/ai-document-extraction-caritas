# API Usage Examples

## 1. Upload and Extract Document

### cURL
```bash
curl -X POST "http://localhost:8000/api/extract" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@/path/to/debt_letter.pdf"
```

### Python
```python
import requests

url = "http://localhost:8000/api/extract"
files = {'file': open('debt_letter.pdf', 'rb')}
response = requests.post(url, files=files)
print(response.json())
```

### Response
```json
{
  "success": true,
  "message": "Document processed successfully",
  "data": {
    "id": 1,
    "original_creditor_name": "Vodafone GmbH",
    "original_creditor_street": "Ferdinand-Braun-Platz 1",
    "original_creditor_postcode": "40549",
    "original_creditor_city": "Düsseldorf",
    "current_agency_name": "Inkasso Müller & Partner",
    "current_agency_street": "Hauptstraße 123",
    "current_agency_postcode": "10115",
    "current_agency_city": "Berlin",
    "letter_date": "2024-01-15T00:00:00",
    "letter_type": "Payment Reminder",
    "amount": 250.50,
    "creditor_reference_code": "VF-2024-001234",
    "agency_reference_code": "IMP-2024-567890",
    "status": "Active",
    "pdf_link": "https://your-bucket.s3.eu-central-1.amazonaws.com/debt-letters/...",
    "created_at": "2024-01-20T10:30:00"
  }
}
```

## 2. List All Letters

### cURL
```bash
curl "http://localhost:8000/api/letters?skip=0&limit=10"
```

### Python
```python
import requests

response = requests.get("http://localhost:8000/api/letters", params={"skip": 0, "limit": 10})
letters = response.json()
for letter in letters:
    print(f"{letter['id']}: {letter['original_creditor_name']} - €{letter['amount']}")
```

## 3. Get Single Letter

### cURL
```bash
curl "http://localhost:8000/api/letters/1"
```

### Python
```python
import requests

letter_id = 1
response = requests.get(f"http://localhost:8000/api/letters/{letter_id}")
letter = response.json()
print(letter)
```

## 4. Export to Excel

### cURL
```bash
curl "http://localhost:8000/api/export" -o debt_letters.xlsx
```

### Python
```python
import requests

response = requests.get("http://localhost:8000/api/export")
with open('debt_letters.xlsx', 'wb') as f:
    f.write(response.content)
print("Excel file downloaded!")
```

## 5. Batch Processing (Script Example)

```python
import requests
import os
from pathlib import Path

API_URL = "http://localhost:8000"

def process_folder(folder_path):
    """Process all PDFs in a folder"""
    pdf_files = Path(folder_path).glob("*.pdf")
    
    results = []
    for pdf_file in pdf_files:
        print(f"Processing: {pdf_file.name}")
        
        with open(pdf_file, 'rb') as f:
            files = {'file': (pdf_file.name, f, 'application/pdf')}
            response = requests.post(f"{API_URL}/api/extract", files=files)
        
        if response.status_code == 200:
            data = response.json()
            results.append({
                'file': pdf_file.name,
                'success': data['success'],
                'creditor': data['data']['original_creditor_name'] if data['data'] else None,
                'amount': data['data']['amount'] if data['data'] else None
            })
        else:
            results.append({
                'file': pdf_file.name,
                'success': False,
                'error': response.text
            })
    
    return results

# Usage
results = process_folder('./debt_letters')
for result in results:
    print(f"{result['file']}: {'✓' if result['success'] else '✗'}")

# Export all to Excel
response = requests.get(f"{API_URL}/api/export")
with open('all_debts.xlsx', 'wb') as f:
    f.write(response.content)
print("\nExported to all_debts.xlsx")
```

## Error Handling

### Invalid File Type
```json
{
  "detail": "Only PDF files are supported"
}
```

### Processing Failed
```json
{
  "detail": "Processing failed: Could not extract text from PDF"
}
```

### Not Found
```json
{
  "detail": "Letter not found"
}
```

## LLM Provider Configuration

The API uses AWS Bedrock with Amazon Nova Pro by default:

```bash
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0
AWS_REGION=eu-central-1
```

**Benefits:**
- No API key management required
- Uses IAM roles for authentication
- Excellent performance with German text
- Cost-effective pricing
- No rate limits

After changing configuration, restart the API:
```bash
docker-compose restart api
# or
uvicorn app.main:app --reload
```

## Testing the API

Run the included test script:

```bash
# Test with a sample PDF
python test_api.py /path/to/sample.pdf

# Or just test endpoints
python test_api.py
```

## Interactive API Documentation

FastAPI provides automatic interactive documentation:

- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
