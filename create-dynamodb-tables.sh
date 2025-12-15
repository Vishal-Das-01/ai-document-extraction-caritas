#!/bin/bash

# Script to create DynamoDB tables for Debt Collection API

set -e

echo "Creating DynamoDB tables..."
echo ""

# Create debt-letters table
echo "1. Creating debt-letters table..."
aws dynamodb create-table \
  --table-name debt-letters \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region eu-central-1 \
  --tags Key=Application,Value=DebtCollectionAPI \
  2>/dev/null && echo "✓ debt-letters table created" || echo "✓ debt-letters table already exists"

# Create debt-cases table
echo "2. Creating debt-cases table..."
aws dynamodb create-table \
  --table-name debt-cases \
  --attribute-definitions AttributeName=case_id,AttributeType=S \
  --key-schema AttributeName=case_id,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region eu-central-1 \
  --tags Key=Application,Value=DebtCollectionAPI \
  2>/dev/null && echo "✓ debt-cases table created" || echo "✓ debt-cases table already exists"

echo ""
echo "Waiting for tables to become active..."
aws dynamodb wait table-exists --table-name debt-letters --region eu-central-1
aws dynamodb wait table-exists --table-name debt-cases --region eu-central-1

echo ""
echo "========================================="
echo "✓ All tables created successfully!"
echo "========================================="
echo ""
echo "Tables created:"
echo "  - debt-letters"
echo "  - debt-cases"
echo ""
echo "You can now run your application locally!"
echo ""
echo "To verify tables:"
echo "  aws dynamodb list-tables --region eu-central-1"
