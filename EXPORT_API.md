# Export API Documentation

## Overview

The Export API provides secure, case-specific export functionality for debt collection letters. All exports require a valid case ID to ensure data privacy and security.

## Security Model

- **Case-Specific Only**: Exports are restricted to individual cases
- **No Global Exports**: System does not allow exporting all letters at once
- **Case Validation**: Case ID must exist before export
- **Data Privacy**: Only letters linked to the specified case are exported

## Export Formats

### CSV Export
- Plain text format
- Easy to import into spreadsheets
- Smaller file size
- Universal compatibility

### Excel Export
- Rich formatting
- Auto-adjusted column widths
- Professional appearance
- Better for presentations

## API Endpoints

### 1. Export Case Letters to CSV

**GET** `/api/cases/{case_id}/export/csv`

Export all letters for a specific case in CSV format.

**Parameters:**
- `case_id` (path parameter, required): The case identifier

**Example Request:**
```bash
curl "http://localhost:8000/api/cases/CASE-20240115103000001/export/csv" \
  -o case_letters.csv
```

**Response:**
- **Status 200**: CSV file download
- **Status 404**: Case not found or no letters for this case
- **Content-Type**: `text/csv`
- **Filename Format**: `case_{case_id}_{customer_name}_letters.csv`

**Example Filename:**
```
case_CASE-20240115103000001_Max_Mustermann_letters.csv
```

### 2. Export Case Letters to Excel

**GET** `/api/cases/{case_id}/export/excel`

Export all letters for a specific case in Excel format.

**Parameters:**
- `case_id` (path parameter, required): The case identifier

**Example Request:**
```bash
curl "http://localhost:8000/api/cases/CASE-20240115103000001/export/excel" \
  -o case_letters.xlsx
```

**Response:**
- **Status 200**: Excel file download
- **Status 404**: Case not found or no letters for this case
- **Content-Type**: `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`
- **Filename Format**: `case_{case_id}_{customer_name}_letters.xlsx`

**Example Filename:**
```
case_CASE-20240115103000001_Max_Mustermann_letters.xlsx
```

## Export Data Structure

Both CSV and Excel exports include the following columns:

| Column | Description | Example |
|--------|-------------|---------|
| ID | Letter unique identifier | 20240115143000001 |
| Case ID | Associated case identifier | CASE-20240115103000001 |
| Original Creditor | Name of original creditor | Telekom Deutschland GmbH |
| Creditor Street | Creditor street address | Landgrabenweg 151 |
| Creditor Postcode | Creditor postal code | 53227 |
| Creditor City | Creditor city | Bonn |
| Current Agency | Collection agency name | EOS Deutscher Inkasso-Dienst GmbH |
| Agency Street | Agency street address | Steindamm 71 |
| Agency Postcode | Agency postal code | 20099 |
| Agency City | Agency city | Hamburg |
| Letter Date | Date of the letter | 2024-01-10 |
| Letter Type | Type of letter | payment_reminder |
| Amount (€) | Debt amount in euros | 450.50 |
| Creditor Reference | Creditor's reference code | CR-2024-001 |
| Agency Reference | Agency's reference code | AG-2024-567 |
| Status | Letter status | active |
| PDF Link | S3 link to original PDF | https://s3.amazonaws.com/... |
| Created At | Timestamp when letter was added | 2024-01-15T14:30:00 |

## Usage Examples

### Python Example

```python
import requests

# Export case letters to CSV
case_id = "CASE-20240115103000001"
response = requests.get(f"http://localhost:8000/api/cases/{case_id}/export/csv")

if response.status_code == 200:
    # Save to file
    with open(f"case_{case_id}.csv", "wb") as f:
        f.write(response.content)
    print("Export successful!")
elif response.status_code == 404:
    print("Case not found or no letters available")
else:
    print(f"Error: {response.text}")
```

### JavaScript Example

```javascript
// Export case letters to Excel
const caseId = "CASE-20240115103000001";
const url = `http://localhost:8000/api/cases/${caseId}/export/excel`;

fetch(url)
  .then(response => {
    if (response.ok) {
      return response.blob();
    }
    throw new Error('Export failed');
  })
  .then(blob => {
    // Create download link
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `case_${caseId}.xlsx`;
    a.click();
  })
  .catch(error => console.error('Error:', error));
```

### cURL Examples

**Download CSV:**
```bash
curl -X GET "http://localhost:8000/api/cases/CASE-001/export/csv" \
  -H "Accept: text/csv" \
  -o case_letters.csv
```

**Download Excel:**
```bash
curl -X GET "http://localhost:8000/api/cases/CASE-001/export/excel" \
  -H "Accept: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" \
  -o case_letters.xlsx
```

## Error Responses

### Case Not Found (404)
```json
{
  "detail": "Case not found"
}
```

### No Letters Found (404)
```json
{
  "detail": "No letters found for this case"
}
```

### Invalid Case ID (422)
```json
{
  "detail": [
    {
      "loc": ["path", "case_id"],
      "msg": "field required",
      "type": "value_error.missing"
    }
  ]
}
```

## Best Practices

1. **Verify Case Exists**: Check case exists before attempting export
2. **Handle Empty Cases**: Handle 404 responses for cases with no letters
3. **Use Appropriate Format**: 
   - CSV for data processing and imports
   - Excel for reports and presentations
4. **Filename Handling**: The API provides descriptive filenames automatically
5. **Error Handling**: Always check response status codes

## Integration Workflow

```
1. Create Case
   POST /api/cases
   
2. Upload Letters
   POST /api/extract (with case_id)
   
3. Verify Letters
   GET /api/cases/{case_id}/letters
   
4. Export Data
   GET /api/cases/{case_id}/export/csv
   or
   GET /api/cases/{case_id}/export/excel
```

## Security Considerations

- Exports are case-scoped to prevent unauthorized data access
- No endpoint exists to export all system letters
- Case validation ensures only valid cases can be exported
- Consider implementing authentication/authorization for production use
- Audit logging recommended for export operations

## Performance Notes

- Export performance depends on number of letters in the case
- CSV exports are generally faster than Excel
- Large cases (>1000 letters) may take longer to process
- Consider pagination for very large datasets
