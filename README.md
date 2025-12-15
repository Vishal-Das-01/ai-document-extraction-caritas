# Debt Collection Document Extraction API

AI-powered FastAPI application for extracting structured data from German debt collection letters using AWS Bedrock, deployed on EC2 with Docker.

## Features

- **Document Upload**: Upload PDF debt collection letters
- **OCR Processing**: Extract text from both digital and scanned PDFs
- **AI Extraction**: AWS Bedrock (Amazon Nova Pro) for structured data extraction
- **Case Management**: Organize letters by customer cases
- **S3 Storage**: Store original PDFs in AWS S3
- **DynamoDB**: Serverless, scalable NoSQL database
- **Export**: Export case data to CSV or Excel format
- **Docker Deployment**: Simple containerized deployment on EC2

## Architecture

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────┐
│      EC2 + Docker Container     │
│  ┌───────────────────────────┐  │
│  │   FastAPI Application     │  │
│  └───────────────────────────┘  │
│         │                        │
│  ┌──────┴──────┐                │
│  │  IAM Role   │                │
│  └─────────────┘                │
└──────┬──────────────────────────┘
       │
   ┌───┴────┬──────────┬──────────┐
   ▼        ▼          ▼          ▼
┌─────┐ ┌────────┐ ┌────────┐ ┌────────┐
│ S3  │ │DynamoDB│ │Bedrock │ │  OCR   │
└─────┘ └────────┘ └────────┘ └────────┘
```

## Quick Start

### Production Deployment (EC2 + Docker)

**Prerequisites:**
- AWS EC2 instance (Ubuntu 22.04, t3.medium recommended)
- IAM role attached with S3, DynamoDB, and Bedrock permissions
- SSH access to EC2

**Deploy in 3 steps:**

```bash
# 1. Clone repository on EC2
git clone <your-repo-url>
cd aws-hackton-caritas-backend

# 2. Setup Docker (one-time)
chmod +x ec2-docker-setup.sh
./ec2-docker-setup.sh
# Log out and log back in after this step

# 3. Deploy application
chmod +x ec2-docker-deploy.sh
./ec2-docker-deploy.sh
```

Your API will be running at `http://YOUR_EC2_IP`

📖 **Detailed guides:**
- [EC2 Docker Deployment Guide](EC2_DOCKER_GUIDE.md)
- [IAM Role Setup](EC2_IAM_SETUP.md)

### Local Development

### 1. Install Dependencies

```bash
pip install -r requirements.txt
```

### 2. Install System Dependencies

**Tesseract OCR:**
```bash
# macOS
brew install tesseract tesseract-lang

# Ubuntu/Debian
sudo apt-get install tesseract-ocr tesseract-ocr-deu

# Windows
# Download from: https://github.com/UB-Mannheim/tesseract/wiki
```

**Poppler (for pdf2image):**
```bash
# macOS
brew install poppler

# Ubuntu/Debian
sudo apt-get install poppler-utils
```

### 3. Configure Environment

Copy `.env.example` to `.env` and fill in your credentials:

```bash
cp .env.example .env
```

Edit `.env` with your actual values:
- AWS credentials (or use IAM role on EC2)
- AWS region and S3 bucket name
- DynamoDB table names
- Bedrock model configuration

### 4. Create DynamoDB Tables

```bash
# Create tables in AWS (one-time setup)
chmod +x create-dynamodb-tables.sh
./create-dynamodb-tables.sh
```

### 5. Run the Application

```bash
uvicorn app.main:app --reload
```

API will be available at: `http://localhost:8000`

## API Endpoints

### Upload & Extract
```bash
POST /api/extract
Content-Type: multipart/form-data

# Upload a PDF file
curl -X POST "http://localhost:8000/api/extract" \
  -F "file=@debt_letter.pdf"
```

### List All Letters
```bash
GET /api/letters?skip=0&limit=100
```

### Get Single Letter
```bash
GET /api/letters/{letter_id}
```

### Export to Excel
```bash
GET /api/export

# Download Excel file
curl "http://localhost:8000/api/export" -o debt_letters.xlsx
```

## Data Schema

Each extracted letter contains:

| Field | Description |
|-------|-------------|
| Original Creditor | Name and full address of the original creditor |
| Current Agency | Name and full address of the collection agency |
| Letter Date | Date the letter was issued |
| Letter Type | Warning, Invoice, Payment Reminder, etc. |
| Amount | Total amount demanded |
| Reference Codes | Aktenzeichen from creditor and agency |
| Status | Active or Superseded |
| PDF Link | S3 URL to original document |

## LLM Configuration

The application uses AWS Bedrock with Amazon Nova Pro by default:

```bash
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0
```

Benefits of Bedrock:
- No API key management required
- Uses IAM roles for authentication
- Excellent performance with German text
- Cost-effective pricing

## Development

### Project Structure
```
.
├── app/
│   ├── main.py              # FastAPI application
│   ├── models.py            # Data models
│   ├── schemas.py           # Pydantic schemas
│   ├── config.py            # Configuration
│   └── services/
│       ├── ocr.py           # OCR service
│       ├── storage.py       # S3 storage
│       ├── dynamodb_service.py  # DynamoDB operations
│       ├── case_service.py      # Case management
│       ├── llm_base.py      # LLM base class
│       ├── llm_bedrock.py   # AWS Bedrock implementation
│       ├── llm_factory.py   # LLM factory
│       └── export.py        # CSV/Excel export
├── requirements.txt
├── create-dynamodb-tables.sh
└── .env
```

## Next Steps

- [ ] Add batch processing endpoint
- [ ] Implement document linking logic (Phase 2)
- [ ] Add classification/prioritization (Phase 2)
- [ ] Create web UI for counselors
- [ ] Add authentication & authorization
- [ ] Implement status update workflow
