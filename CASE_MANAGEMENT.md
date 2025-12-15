# Case Management API Documentation

## Overview

The Case Management API allows you to create and manage debt collection cases, linking multiple debt letters to individual customer cases.

## Database Structure

### Cases Table (DynamoDB: `debt-cases`)
- **case_id** (Primary Key): Unique case identifier
- **customer_first_name**: Customer's first name
- **customer_last_name**: Customer's last name
- **customer_full_name**: Full name (auto-generated)
- **debt_counselor_name**: Assigned debt counselor
- **status**: Case status (default: "active")
- **letter_count**: Number of letters linked to this case
- **total_debt_amount**: Sum of all debt amounts
- **created_at**: Timestamp
- **updated_at**: Timestamp

### Letters Table (DynamoDB: `debt-letters`)
- Now includes **case_id** field to link letters to cases

## API Endpoints

### 1. Create a New Case

**POST** `/api/cases`

Create a new debt collection case for a customer.

**Request Body:**
```json
{
  "customer_first_name": "John",
  "customer_last_name": "Doe",
  "debt_counselor_name": "Jane Smith",
  "case_id": "CASE-001"  // Optional, auto-generated if not provided
}
```

**Response:**
```json
{
  "case_id": "CASE-001",
  "customer_first_name": "John",
  "customer_last_name": "Doe",
  "customer_full_name": "John Doe",
  "debt_counselor_name": "Jane Smith",
  "status": "active",
  "letter_count": 0,
  "total_debt_amount": 0.0,
  "created_at": "2024-01-15T10:30:00",
  "updated_at": "2024-01-15T10:30:00"
}
```

### 2. List All Cases

**GET** `/api/cases?limit=100&last_key=CASE-001`

List all cases with pagination support.

**Query Parameters:**
- `limit` (optional): Maximum number of cases to return (default: 100)
- `last_key` (optional): Last case_id from previous page for pagination

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "case_id": "CASE-001",
      "customer_full_name": "John Doe",
      "debt_counselor_name": "Jane Smith",
      "status": "active",
      "letter_count": 3,
      "total_debt_amount": 1250.50,
      "created_at": "2024-01-15T10:30:00",
      "updated_at": "2024-01-15T14:20:00"
    }
  ],
  "count": 1,
  "last_evaluated_key": null
}
```

### 3. Get a Specific Case

**GET** `/api/cases/{case_id}`

Retrieve details of a specific case.

**Response:**
```json
{
  "case_id": "CASE-001",
  "customer_first_name": "John",
  "customer_last_name": "Doe",
  "customer_full_name": "John Doe",
  "debt_counselor_name": "Jane Smith",
  "status": "active",
  "letter_count": 3,
  "total_debt_amount": 1250.50,
  "created_at": "2024-01-15T10:30:00",
  "updated_at": "2024-01-15T14:20:00"
}
```

### 4. Get All Letters for a Case

**GET** `/api/cases/{case_id}/letters`

Retrieve all debt letters associated with a specific case.

**Response:**
```json
{
  "success": true,
  "case_id": "CASE-001",
  "customer_name": "John Doe",
  "data": [
    {
      "id": "20240115143000001",
      "case_id": "CASE-001",
      "original_creditor_name": "Telekom Deutschland GmbH",
      "amount": 450.50,
      "letter_date": "2024-01-10",
      "letter_type": "payment_reminder",
      "status": "active",
      "pdf_link": "https://s3.amazonaws.com/..."
    }
  ],
  "count": 3
}
```

### 5. Update a Case

**PUT** `/api/cases/{case_id}`

Update case information.

**Request Body:**
```json
{
  "customer_first_name": "John",
  "customer_last_name": "Smith",
  "debt_counselor_name": "Jane Doe",
  "status": "closed"
}
```

All fields are optional - only include fields you want to update.

**Response:**
```json
{
  "success": true,
  "message": "Case updated successfully",
  "data": {
    "case_id": "CASE-001",
    "customer_first_name": "John",
    "customer_last_name": "Smith",
    "customer_full_name": "John Smith",
    "debt_counselor_name": "Jane Doe",
    "status": "closed",
    "letter_count": 3,
    "total_debt_amount": 1250.50,
    "created_at": "2024-01-15T10:30:00",
    "updated_at": "2024-01-15T16:45:00"
  }
}
```

### 6. Delete a Case

**DELETE** `/api/cases/{case_id}`

Delete a case (note: this does not delete associated letters).

**Response:**
```json
{
  "success": true,
  "message": "Case CASE-001 deleted successfully"
}
```

### 7. Extract PDF with Case Link (Updated)

**POST** `/api/extract`

Upload a PDF and link extracted letters to a case.

**Form Data:**
- `file`: PDF file (required)
- `case_id`: Case ID to link letters to (optional)

**Example using curl:**
```bash
curl -X POST "http://localhost:8000/api/extract" \
  -F "file=@debt_letter.pdf" \
  -F "case_id=CASE-001"
```

**Response:**
```json
{
  "success": true,
  "message": "Document processed successfully. Found 2 letter(s). Linked to case CASE-001.",
  "data": [
    {
      "id": "20240115143000001",
      "case_id": "CASE-001",
      "original_creditor_name": "Telekom Deutschland GmbH",
      "amount": 450.50,
      "letter_date": "2024-01-10",
      "letter_type": "payment_reminder",
      "status": "active"
    }
  ],
  "letters_count": 2
}
```

## Workflow Example

### Complete Case Management Workflow

1. **Create a case for a new customer:**
```bash
curl -X POST "http://localhost:8000/api/cases" \
  -H "Content-Type: application/json" \
  -d '{
    "customer_first_name": "Maria",
    "customer_last_name": "Schmidt",
    "debt_counselor_name": "Thomas Mueller"
  }'
```

2. **Upload debt letters and link to the case:**
```bash
curl -X POST "http://localhost:8000/api/extract" \
  -F "file=@letter1.pdf" \
  -F "case_id=CASE-20240115103000001"
```

3. **View all letters for the case:**
```bash
curl "http://localhost:8000/api/cases/CASE-20240115103000001/letters"
```

4. **Update case status when resolved:**
```bash
curl -X PUT "http://localhost:8000/api/cases/CASE-20240115103000001" \
  -H "Content-Type: application/json" \
  -d '{"status": "resolved"}'
```

## Benefits

- **Organized Case Management**: Group all debt letters by customer case
- **Automatic Tracking**: Letter count and total debt amount automatically updated
- **Easy Retrieval**: Quickly find all letters for a specific customer
- **Counselor Assignment**: Track which debt counselor is handling each case
- **Status Tracking**: Monitor case progress (active, resolved, closed, etc.)

## Export Endpoints

All export endpoints are case-specific for security and data privacy. You must provide a case ID to export letters.

### Export Case Letters to CSV

**GET** `/api/cases/{case_id}/export/csv`

Export all letters for a specific case to CSV format.

**Example:**
```bash
curl "http://localhost:8000/api/cases/CASE-001/export/csv" \
  -o case_letters.csv
```

**Response:** CSV file download with filename format: `case_{case_id}_{customer_name}_letters.csv`

**CSV Columns:**
- ID
- Case ID
- Original Creditor
- Creditor Street
- Creditor Postcode
- Creditor City
- Current Agency
- Agency Street
- Agency Postcode
- Agency City
- Letter Date
- Letter Type
- Amount (€)
- Creditor Reference
- Agency Reference
- Status
- PDF Link
- Created At

### Export Case Letters to Excel

**GET** `/api/cases/{case_id}/export/excel`

Export all letters for a specific case to Excel format.

**Example:**
```bash
curl "http://localhost:8000/api/cases/CASE-001/export/excel" \
  -o case_letters.xlsx
```

**Response:** Excel file download with filename format: `case_{case_id}_{customer_name}_letters.xlsx`

## Notes

- Case IDs are auto-generated with format `CASE-YYYYMMDDHHMMSSffffff` if not provided
- Letter count and total debt amount are automatically incremented when letters are linked
- Letters can be uploaded without a case_id (for backward compatibility)
- The system uses DynamoDB for scalable, serverless storage
- Export functions support both CSV and Excel formats
- Case-specific exports include the case ID and customer name in the filename
