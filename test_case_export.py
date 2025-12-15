#!/usr/bin/env python3
"""
Test script for case management and CSV export functionality
"""
import requests
import json

BASE_URL = "http://localhost:8000"

def test_case_management():
    """Test case management workflow"""
    
    print("=" * 60)
    print("Testing Case Management and CSV Export")
    print("=" * 60)
    
    # 1. Create a new case
    print("\n1. Creating a new case...")
    case_data = {
        "customer_first_name": "Max",
        "customer_last_name": "Mustermann",
        "debt_counselor_name": "Anna Schmidt"
    }
    
    response = requests.post(f"{BASE_URL}/api/cases", json=case_data)
    if response.status_code == 200:
        case = response.json()
        case_id = case['case_id']
        print(f"✓ Case created successfully!")
        print(f"  Case ID: {case_id}")
        print(f"  Customer: {case['customer_full_name']}")
        print(f"  Counselor: {case['debt_counselor_name']}")
    else:
        print(f"✗ Failed to create case: {response.text}")
        return
    
    # 2. List all cases
    print("\n2. Listing all cases...")
    response = requests.get(f"{BASE_URL}/api/cases")
    if response.status_code == 200:
        result = response.json()
        print(f"✓ Found {result['count']} case(s)")
        for case in result['data']:
            print(f"  - {case['case_id']}: {case['customer_full_name']} ({case['letter_count']} letters)")
    else:
        print(f"✗ Failed to list cases: {response.text}")
    
    # 3. Get specific case
    print(f"\n3. Getting case details for {case_id}...")
    response = requests.get(f"{BASE_URL}/api/cases/{case_id}")
    if response.status_code == 200:
        case = response.json()
        print(f"✓ Case details retrieved")
        print(f"  Status: {case['status']}")
        print(f"  Letter Count: {case['letter_count']}")
        print(f"  Total Debt: €{case['total_debt_amount']}")
    else:
        print(f"✗ Failed to get case: {response.text}")
    
    # 4. Upload a PDF linked to the case (simulated - requires actual PDF)
    print(f"\n4. To upload a PDF linked to this case, use:")
    print(f"   curl -X POST '{BASE_URL}/api/extract' \\")
    print(f"     -F 'file=@your_letter.pdf' \\")
    print(f"     -F 'case_id={case_id}'")
    
    # 5. Export case letters to CSV
    print("\n5. Testing case-specific CSV export...")
    print(f"   Export case letters: GET {BASE_URL}/api/cases/{case_id}/export/csv")
    
    # Try to export case letters (will be empty if no letters uploaded)
    response = requests.get(f"{BASE_URL}/api/cases/{case_id}/export/csv")
    if response.status_code == 200:
        print(f"✓ CSV export successful")
        print(f"  Content-Type: {response.headers.get('content-type')}")
        print(f"  Content-Disposition: {response.headers.get('content-disposition')}")
    elif response.status_code == 404:
        print(f"✓ No letters found for this case (expected if no PDFs uploaded)")
    else:
        print(f"✗ Export failed: {response.text}")
    
    # 6. Update case
    print(f"\n6. Updating case status...")
    update_data = {"status": "in_progress"}
    response = requests.put(f"{BASE_URL}/api/cases/{case_id}", json=update_data)
    if response.status_code == 200:
        result = response.json()
        print(f"✓ Case updated successfully")
        print(f"  New status: {result['data']['status']}")
    else:
        print(f"✗ Failed to update case: {response.text}")
    
    # 7. Get case letters
    print(f"\n7. Getting letters for case {case_id}...")
    response = requests.get(f"{BASE_URL}/api/cases/{case_id}/letters")
    if response.status_code == 200:
        result = response.json()
        print(f"✓ Found {result['count']} letter(s) for this case")
    else:
        print(f"✗ Failed to get case letters: {response.text}")
    
    print("\n" + "=" * 60)
    print("Test completed!")
    print("=" * 60)
    print(f"\nCase ID for testing: {case_id}")
    print("\nAvailable endpoints:")
    print(f"  - View case: {BASE_URL}/api/cases/{case_id}")
    print(f"  - Case letters: {BASE_URL}/api/cases/{case_id}/letters")
    print(f"  - Export CSV: {BASE_URL}/api/cases/{case_id}/export/csv")
    print(f"  - Export Excel: {BASE_URL}/api/cases/{case_id}/export/excel")
    print(f"  - API docs: {BASE_URL}/docs")


if __name__ == "__main__":
    try:
        test_case_management()
    except requests.exceptions.ConnectionError:
        print("✗ Error: Could not connect to the API server.")
        print(f"  Make sure the server is running at {BASE_URL}")
    except Exception as e:
        print(f"✗ Error: {str(e)}")
