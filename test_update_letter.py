"""
Test script for Update Letter functionality
Tests the PUT /api/cases/{case_id}/letters/{letter_id} endpoint
"""
import requests
import json
from datetime import datetime

BASE_URL = "http://localhost:8000"

def print_response(title, response):
    """Pretty print API response"""
    print(f"\n{'='*70}")
    print(f"{title}")
    print(f"{'='*70}")
    print(f"Status Code: {response.status_code}")
    try:
        print(f"Response: {json.dumps(response.json(), indent=2)}")
    except:
        print(f"Response: {response.text}")
    print(f"{'='*70}\n")

def test_update_letter_amount():
    """Test updating letter amount"""
    print("\n🔹 TEST 1: Update Letter Amount")
    
    # You need to provide an actual case_id and letter_id
    case_id = "CASE-20241123123456789"  # Replace with actual case_id
    letter_id = "20241123123456789012"   # Replace with actual letter_id
    
    updates = {
        "amount": 999.99
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE LETTER AMOUNT", response)
    
    if response.status_code == 200:
        data = response.json()["data"]
        print(f"✅ Amount updated to: {data['amount']}")
        return True
    else:
        print("❌ Failed to update amount")
        return False

def test_update_creditor_info():
    """Test updating original creditor information"""
    print("\n🔹 TEST 2: Update Original Creditor Info")
    
    case_id = "CASE-20241123123456789"
    letter_id = "20241123123456789012"
    
    updates = {
        "original_creditor_name": "Updated Creditor GmbH",
        "original_creditor_street": "New Street 123",
        "original_creditor_postcode": "10115",
        "original_creditor_city": "Berlin"
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE CREDITOR INFO", response)
    
    if response.status_code == 200:
        print("✅ Creditor information updated")
        return True
    else:
        print("❌ Failed to update creditor info")
        return False

def test_update_agency_info():
    """Test updating current agency information"""
    print("\n🔹 TEST 3: Update Current Agency Info")
    
    case_id = "CASE-20241123123456789"
    letter_id = "20241123123456789012"
    
    updates = {
        "current_agency_name": "New Collection Agency AG",
        "current_agency_street": "Collection Street 456",
        "current_agency_postcode": "20095",
        "current_agency_city": "Hamburg"
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE AGENCY INFO", response)
    
    if response.status_code == 200:
        print("✅ Agency information updated")
        return True
    else:
        print("❌ Failed to update agency info")
        return False

def test_update_letter_type_and_status():
    """Test updating letter type and status"""
    print("\n🔹 TEST 4: Update Letter Type and Status")
    
    case_id = "CASE-20241123123456789"
    letter_id = "20241123123456789012"
    
    updates = {
        "letter_type": "Final Notice",
        "status": "Superseded"
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE TYPE AND STATUS", response)
    
    if response.status_code == 200:
        data = response.json()["data"]
        print(f"✅ Letter type: {data['letter_type']}")
        print(f"✅ Status: {data['status']}")
        return True
    else:
        print("❌ Failed to update type and status")
        return False

def test_update_reference_codes():
    """Test updating reference codes"""
    print("\n🔹 TEST 5: Update Reference Codes")
    
    case_id = "CASE-20241123123456789"
    letter_id = "20241123123456789012"
    
    updates = {
        "creditor_reference_code": "CRED-2024-9999",
        "agency_reference_code": "AGY-2024-8888"
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE REFERENCE CODES", response)
    
    if response.status_code == 200:
        print("✅ Reference codes updated")
        return True
    else:
        print("❌ Failed to update reference codes")
        return False

def test_update_multiple_fields():
    """Test updating multiple fields at once"""
    print("\n🔹 TEST 6: Update Multiple Fields")
    
    case_id = "CASE-20241123123456789"
    letter_id = "20241123123456789012"
    
    updates = {
        "amount": 1500.50,
        "letter_type": "Court Notice",
        "status": "Active",
        "original_creditor_name": "Multi-Update Creditor",
        "creditor_reference_code": "MULTI-2024-001"
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE MULTIPLE FIELDS", response)
    
    if response.status_code == 200:
        print("✅ Multiple fields updated successfully")
        return True
    else:
        print("❌ Failed to update multiple fields")
        return False

def test_update_wrong_case():
    """Test updating letter with wrong case_id"""
    print("\n🔹 TEST 7: Update Letter with Wrong Case ID")
    
    case_id = "CASE-WRONG"
    letter_id = "20241123123456789012"
    
    updates = {
        "amount": 500.00
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE WITH WRONG CASE", response)
    
    if response.status_code == 404:
        print("✅ Correctly returned 404 for wrong case")
        return True
    else:
        print("❌ Should have returned 404")
        return False

def demo_complete_workflow():
    """
    Complete workflow demonstration:
    1. Create case
    2. Upload letter (extract)
    3. Update letter
    4. View updated letter
    """
    print("\n" + "="*70)
    print("COMPLETE WORKFLOW DEMONSTRATION")
    print("="*70)
    
    # Step 1: Create a case
    print("\n📝 Step 1: Creating a new case...")
    case_data = {
        "customer_first_name": "Test",
        "customer_last_name": "Customer",
        "debt_counselor_name": "Demo Counselor"
    }
    response = requests.post(f"{BASE_URL}/api/cases", json=case_data)
    
    if response.status_code != 200:
        print("❌ Failed to create case")
        return
    
    case_id = response.json()["case_id"]
    print(f"✅ Case created: {case_id}")
    
    # Step 2: Get case letters (should be empty initially)
    print(f"\n📋 Step 2: Getting letters for case {case_id}...")
    response = requests.get(f"{BASE_URL}/api/cases/{case_id}/letters")
    
    if response.status_code != 200:
        print("❌ Failed to get letters")
        return
    
    letters = response.json()["data"]
    print(f"✅ Found {len(letters)} letter(s)")
    
    if len(letters) == 0:
        print("⚠️  No letters in case yet. Upload a PDF to /api/extract with case_id parameter")
        print(f"   curl -X POST {BASE_URL}/api/extract -F 'file=@letter.pdf' -F 'case_id={case_id}'")
        return
    
    # Step 3: Update the first letter
    letter_id = letters[0]["id"]
    print(f"\n✏️  Step 3: Updating letter {letter_id}...")
    
    updates = {
        "amount": 2500.75,
        "status": "Active",
        "letter_type": "Final Notice"
    }
    
    response = requests.put(
        f"{BASE_URL}/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print_response("UPDATE LETTER", response)
    
    if response.status_code == 200:
        print("✅ Letter updated successfully")
    else:
        print("❌ Failed to update letter")
        return
    
    # Step 4: View updated letter
    print(f"\n👁️  Step 4: Viewing updated letter...")
    response = requests.get(f"{BASE_URL}/api/letters/{letter_id}")
    print_response("GET UPDATED LETTER", response)
    
    print(f"\n💡 Case ID: {case_id}")
    print(f"💡 Letter ID: {letter_id}")

def print_usage_examples():
    """Print usage examples"""
    print("\n" + "="*70)
    print("USAGE EXAMPLES")
    print("="*70)
    
    print("\n1. Update letter amount:")
    print("""
    curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \\
      -H "Content-Type: application/json" \\
      -d '{"amount": 999.99}'
    """)
    
    print("\n2. Update creditor information:")
    print("""
    curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \\
      -H "Content-Type: application/json" \\
      -d '{
        "original_creditor_name": "New Creditor GmbH",
        "original_creditor_city": "Berlin"
      }'
    """)
    
    print("\n3. Update letter type and status:")
    print("""
    curl -X PUT "http://localhost:8000/api/cases/CASE-123/letters/LETTER-456" \\
      -H "Content-Type: application/json" \\
      -d '{
        "letter_type": "Court Notice",
        "status": "Superseded"
      }'
    """)
    
    print("\n4. Python example:")
    print("""
    import requests
    
    case_id = "CASE-123"
    letter_id = "LETTER-456"
    updates = {
        "amount": 1500.00,
        "status": "Active"
    }
    
    response = requests.put(
        f"http://localhost:8000/api/cases/{case_id}/letters/{letter_id}",
        json=updates
    )
    print(response.json())
    """)

if __name__ == "__main__":
    print("\n" + "="*70)
    print("UPDATE LETTER FUNCTIONALITY - TEST SUITE")
    print("="*70)
    
    # Check if API is running
    try:
        health_response = requests.get(f"{BASE_URL}/health")
        if health_response.status_code != 200:
            print("❌ API is not running. Please start the server first.")
            print("   Run: uvicorn app.main:app --reload")
            exit(1)
    except requests.exceptions.ConnectionError:
        print("❌ Cannot connect to API at", BASE_URL)
        print("   Please start the server: uvicorn app.main:app --reload")
        exit(1)
    
    print("✅ API is running\n")
    
    # Print usage examples
    print_usage_examples()
    
    # Run complete workflow demo
    demo_complete_workflow()
    
    print("\n" + "="*70)
    print("To run individual tests, update the case_id and letter_id in the")
    print("test functions and uncomment the tests you want to run.")
    print("="*70 + "\n")
