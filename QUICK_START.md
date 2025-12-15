# Quick Start Guide

## 🚀 Get Running in 5 Minutes

### Prerequisites
- Python 3.11+
- Tesseract OCR
- Poppler
- AWS account with S3, DynamoDB, and Bedrock access
- AWS credentials configured (or IAM role on EC2)

### Step 1: Clone & Setup
```bash
# Clone repository
git clone <your-repo-url>
cd aws-hackton-caritas-backend

# Copy environment template
cp .env.example .env
# Edit .env with your AWS credentials

# Install dependencies
pip install -r requirements.txt
```

### Step 2: Configure Environment

Edit `.env`:
```bash
# LLM Configuration
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0

# AWS Configuration
AWS_REGION=eu-central-1
S3_BUCKET_NAME=your-bucket-name

# DynamoDB Tables
DYNAMODB_TABLE=debt-letters
DYNAMODB_CASE_TABLE=debt-cases

# Leave AWS credentials empty if using IAM role (recommended for EC2)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
```

### Step 3: Create DynamoDB Tables
```bash
# Create tables in AWS (one-time setup)
chmod +x create-dynamodb-tables.sh
./create-dynamodb-tables.sh

# Or manually via AWS CLI
aws dynamodb create-table --table-name debt-letters --attribute-definitions AttributeName=id,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST
aws dynamodb create-table --table-name debt-cases --attribute-definitions AttributeName=case_id,AttributeType=S --key-schema AttributeName=case_id,KeyType=HASH --billing-mode PAY_PER_REQUEST
```

### Step 4: Start the API
```bash
# Development mode
uvicorn app.main:app --reload

# Or with Docker
docker-compose up -d
```

### Step 5: Test It!
```bash
# Open browser
open http://localhost:8000/docs

# Or test with sample PDF
python test_api.py sample.pdf
```

## 📝 Common Commands

```bash
# Start API
make run

# Start with Docker
make docker-up

# View logs
make docker-logs

# Stop Docker
make docker-down

# Clean cache
make clean
```

## 🧪 Testing

### Upload a Document
```bash
curl -X POST "http://localhost:8000/api/extract" \
  -F "file=@debt_letter.pdf"
```

### List All Letters
```bash
curl "http://localhost:8000/api/letters"
```

### Export to Excel
```bash
curl "http://localhost:8000/api/export" -o output.xlsx
```

## 🔧 Troubleshooting

### "Tesseract not found"
```bash
# macOS
brew install tesseract tesseract-lang

# Ubuntu
sudo apt-get install tesseract-ocr tesseract-ocr-deu
```

### "Poppler not found"
```bash
# macOS
brew install poppler

# Ubuntu
sudo apt-get install poppler-utils
```

### "DynamoDB connection failed"
```bash
# Check AWS credentials
aws sts get-caller-identity

# Verify tables exist
aws dynamodb list-tables

# Check table status
aws dynamodb describe-table --table-name debt-letters
```

### "S3 upload failed"
- Check AWS credentials in `.env`
- Verify bucket exists and has correct permissions
- Ensure region matches your bucket

### "LLM extraction failed"
- Verify API key is correct
- Check API quota/limits
- Try switching provider in `.env`

## 📚 Documentation

- **API Docs**: http://localhost:8000/docs
- **Architecture**: See `ARCHITECTURE.md`
- **API Examples**: See `API_EXAMPLES.md`
- **Full README**: See `README.md`

## 🎯 Next Steps

1. Upload sample debt letters
2. Review extracted data in DynamoDB
3. Export to Excel and share with counselors
4. Adjust LLM prompt if needed (in `app/services/llm_base.py`)
5. Add more letter types to enum if needed

## 💡 Tips

- Use the interactive docs at `/docs` for testing
- Check logs for debugging: `docker-compose logs -f api`
- AWS Bedrock (Nova Pro) provides excellent results with no API key management
- Keep original PDFs in S3 for reference
- DynamoDB scales automatically with your workload
- Export regularly to Excel for counselor review

## 🆘 Need Help?

- Check the logs: `docker-compose logs api`
- Review error messages in API response
- Verify all environment variables are set
- Test with a simple digital PDF first
- Check system dependencies are installed
