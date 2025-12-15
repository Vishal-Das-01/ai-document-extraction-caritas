#!/usr/bin/env python3
"""
Quick test script for the API
"""
import requests
import sys

BASE_URL = "http://localhost:8000"


def test_health():
    """Test if API is running"""
    print("Testing API health...")
    response = requests.get(f"{BASE_URL}/")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}\n")
    return response.status_code == 200


def test_upload(pdf_path: str):
    """Test document upload and extraction"""
    print(f"Testing document upload: {pdf_path}")
    
    with open(pdf_path, 'rb') as f:
        files = {'file': (pdf_path, f, 'application/pdf')}
        response = requests.post(f"{BASE_URL}/api/extract", files=files)
    
    print(f"Status: {response.status_code}")
    if response.status_code == 200:
        data = response.json()
        print(f"Success: {data['success']}")
        print(f"Message: {data['message']}")
        if data['data']:
            print(f"Extracted Data:")
            print(f"  - Original Creditor: {data['data']['original_creditor_name']}")
            print(f"  - Current Agency: {data['data']['current_agency_name']}")
            print(f"  - Amount: €{data['data']['amount']}")
            print(f"  - Letter Date: {data['data']['letter_date']}")
            print(f"  - Letter Type: {data['data']['letter_type']}")
    else:
        print(f"Error: {response.text}")
    print()


def test_list_letters():
    """Test listing all letters"""
    print("Testing list letters...")
    response = requests.get(f"{BASE_URL}/api/letters")
    print(f"Status: {response.status_code}")
    if response.status_code == 200:
        letters = response.json()
        print(f"Total letters: {len(letters)}")
        for letter in letters[:3]:  # Show first 3
            print(f"  - ID {letter['id']}: {letter['original_creditor_name']} - €{letter['amount']}")
    print()


def test_export():
    """Test Excel export"""
    print("Testing Excel export...")
    response = requests.get(f"{BASE_URL}/api/export")
    print(f"Status: {response.status_code}")
    if response.status_code == 200:
        with open('test_export.xlsx', 'wb') as f:
            f.write(response.content)
        print("Excel file saved as: test_export.xlsx")
    print()


if __name__ == "__main__":
    if not test_health():
        print("API is not running. Start it with: uvicorn app.main:app --reload")
        sys.exit(1)
    
    # Test upload if PDF path provided
    if len(sys.argv) > 1:
        test_upload(sys.argv[1])
    
    # Test other endpoints
    test_list_letters()
    test_export()
