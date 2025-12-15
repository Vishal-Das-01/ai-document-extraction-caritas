# System Architecture

## Overview

The Debt Collection Document Extraction API is built with a cloud-native, serverless architecture using Docker containers on AWS EC2, with DynamoDB for scalable data storage and AWS Bedrock for AI-powered extraction.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  (Web UI / cURL / Python Script / Postman)                      │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    AWS EC2 Instance                              │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │              Docker Container (Port 80)                     │ │
│  │  ┌──────────────────────────────────────────────────────┐  │ │
│  │  │         FastAPI Application (app/main.py)            │  │ │
│  │  │                                                        │  │ │
│  │  │  Endpoints:                                           │  │ │
│  │  │  • POST /api/extract         - Upload & extract      │  │ │
│  │  │  • POST /api/cases           - Create case           │  │ │
│  │  │  • GET  /api/cases           - List cases            │  │ │
│  │  │  • GET  /api/cases/{id}      - Get case details      │  │ │
│  │  │  • GET  /api/cases/{id}/letters - Get case letters   │  │ │
│  │  │  • GET  /api/letters         - List letters          │  │ │
│  │  │  • GET  /api/cases/{id}/export/csv - Export CSV      │  │ │
│  │  │  • GET  /api/cases/{id}/export/excel - Export Excel  │  │ │
│  │  └────┬──────────┬──────────┬──────────┬────────────────┘  │ │
│  │       │          │          │          │                    │ │
│  │       ▼          ▼          ▼          ▼                    │ │
│  │  ┌────────┐ ┌────────┐ ┌────────┐ ┌──────────┐            │ │
│  │  │  OCR   │ │  LLM   │ │Storage │ │  Export  │            │ │
│  │  │Service │ │Service │ │Service │ │  Service │            │ │
│  │  │        │ │        │ │        │ │          │            │ │
│  │  │PyMuPDF │ │Bedrock │ │  S3    │ │CSV/Excel │            │ │
│  │  │Tesseract│ │Factory │ │        │ │          │            │ │
│  │  └────────┘ └────┬───┘ └────────┘ └──────────┘            │ │
│  │                  │                                          │ │
│  └──────────────────┼──────────────────────────────────────────┘ │
│                     │                                            │
│  ┌──────────────────┴──────────────────────────────────────┐   │
│  │              IAM Instance Role                           │   │
│  │  • AmazonS3FullAccess                                    │   │
│  │  • AmazonDynamoDBFullAccess                              │   │
│  │  • AmazonBedrockFullAccess                               │   │
│  └──────────────────────────────────────────────────────────┘   │
└────────────────────────────┬────────────────────────────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│   AWS S3     │    │  DynamoDB    │    │AWS Bedrock   │
│              │    │              │    │              │
│ PDF Storage  │    │ debt-letters │    │ Nova Pro v1  │
│              │    │ debt-cases   │    │              │
└──────────────┘    └──────────────┘    └──────────────┘
```

## Component Details

### 1. API Layer (`app/main.py`)
- **FastAPI** framework for REST API
- Handles HTTP requests/responses
- Input validation with Pydantic
- Automatic OpenAPI documentation
- Error handling and logging

### 2. Data Models (`app/models.py` & `app/schemas.py`)
- **Pydantic** schemas for request/response validation
- Enums for letter types and status
- Address structure for creditors and agencies
- DynamoDB item structure for NoSQL storage

### 3. OCR Service (`app/services/ocr.py`)
- **Fallback chain approach**:
  1. PyMuPDF for digital PDFs (fast)
  2. Tesseract OCR for scanned documents (slower but accurate)
- Supports German language
- Returns raw text for LLM processing

### 4. LLM Service (Modular Design)

#### Base Class (`app/services/llm_base.py`)
- Abstract interface for all LLM providers
- Common prompt template
- Ensures consistent output format

#### Factory Pattern (`app/services/llm_factory.py`)
- Creates appropriate LLM service based on config
- Easy to add new providers
- Runtime provider switching

#### Implementations
- **AWS Bedrock** (`app/services/llm_bedrock.py`): Amazon Nova Pro v1 (Primary)
- **OpenAI** (`app/services/llm_openai.py`): GPT-4 Turbo
- **Anthropic** (`app/services/llm_anthropic.py`): Claude 3 Opus
- **Google Gemini** (`app/services/llm_gemini.py`): Gemini 2.0 Flash

### 5. Storage Service (`app/services/storage.py`)
- **AWS S3** integration
- Uploads original PDFs
- Generates presigned URLs
- Organized folder structure

### 6. Export Service (`app/services/export.py`)
- **Pandas + OpenPyXL** for Excel generation
- Formats data for counselor workflow
- Auto-adjusts column widths
- In-memory file generation

### 7. Database Layer
- **DynamoDB** for serverless, scalable NoSQL storage
- Two tables: `debt-letters` and `debt-cases`
- Pay-per-request billing mode
- Automatic scaling with traffic
- No server management required

#### DynamoDB Service (`app/services/dynamodb_service.py`)
- Letter CRUD operations
- Case-based letter queries
- Pagination support

#### Case Service (`app/services/case_service.py`)
- Case management operations
- Letter count tracking
- Total debt calculation

## Data Flow

### Document Upload & Extraction Flow

```
1. Client uploads PDF
   ↓
2. API validates file type
   ↓
3. Upload to S3 (parallel)
   ↓
4. OCR extracts text
   ↓
5. LLM extracts structured data
   ↓
6. Save to DynamoDB
   ↓
7. Return structured response
```

### Export Flow

```
1. Client requests export
   ↓
2. Query all letters from DynamoDB
   ↓
3. Convert to DataFrame
   ↓
4. Generate Excel file
   ↓
5. Stream file to client
```

## Database Schema (DynamoDB)

### Table: debt-letters
```
Partition Key: id (String)
Billing Mode: PAY_PER_REQUEST

Attributes:
├── id (PK) - UUID
├── case_id - Link to case
├── original_creditor_name
├── original_creditor_street
├── original_creditor_postcode
├── original_creditor_city
├── current_agency_name
├── current_agency_street
├── current_agency_postcode
├── current_agency_city
├── letter_date
├── letter_type
├── amount
├── creditor_reference_code
├── agency_reference_code
├── status
├── pdf_s3_key
├── pdf_link
├── raw_text
├── created_at
└── updated_at
```

### Table: debt-cases
```
Partition Key: case_id (String)
Billing Mode: PAY_PER_REQUEST

Attributes:
├── case_id (PK) - Custom or UUID
├── customer_first_name
├── customer_last_name
├── customer_full_name
├── debt_counselor_name
├── letter_count
├── total_debt_amount
├── status (active/in_progress/resolved/closed)
├── created_at
└── updated_at
```

## Configuration Management

All configuration is centralized in `app/config.py` using Pydantic Settings:

- **LLM Provider**: bedrock (Amazon Nova Pro v1)
- **Bedrock Model ID**: Configurable inference profile ARN
- **AWS Configuration**: Region, S3 bucket (credentials via IAM role)
- **DynamoDB Tables**: debt-letters, debt-cases
- **Environment**: Development/Production flags

**Environment Variables (.env):**
```bash
# LLM Configuration
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0

# AWS Configuration (empty when using IAM role)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_SESSION_TOKEN=
AWS_REGION=eu-central-1
S3_BUCKET_NAME=aws-hackton-caritas

# DynamoDB Configuration
DYNAMODB_TABLE=debt-letters
DYNAMODB_CASE_TABLE=debt-cases
USE_LOCAL_DYNAMODB=false

# Application Settings
APP_ENV=production
DEBUG=False
```

## Extensibility Points

### Adding a New LLM Provider

The modular architecture makes it easy to add new LLM providers. Here's how we added Google Gemini:

1. Create new file: `app/services/llm_gemini.py`
2. Inherit from `BaseLLMService`
3. Implement `extract_debt_info()` method
4. Add to factory in `llm_factory.py`
5. Update config enum in `config.py`
6. Add API key to `.env.example`

Example (Gemini implementation):
```python
import google.generativeai as genai
from app.services.llm_base import BaseLLMService

class GeminiService(BaseLLMService):
    def __init__(self):
        genai.configure(api_key=settings.gemini_api_key)
        self.model = genai.GenerativeModel('gemini-2.0-flash-exp')
    
    def extract_debt_info(self, text: str) -> DebtLetterExtracted:
        prompt = self._get_extraction_prompt()
        response = self.model.generate_content(
            f"{prompt}\n\n{text}",
            generation_config=genai.GenerationConfig(
                temperature=0.1,
                response_mime_type="application/json"
            )
        )
        result = json.loads(response.text)
        return DebtLetterExtracted(**result)
```

**Supported Providers:**
- OpenAI GPT-4 Turbo
- Anthropic Claude 3 Opus
- Google Gemini 2.0 Flash

### Adding New Document Types

1. Add enum value to `LetterType` in `models.py`
2. Update LLM prompt in `llm_base.py`
3. No code changes needed elsewhere!

### Adding New Fields

1. Add field to Pydantic schemas
2. Update DynamoDB service to handle new field
3. Update LLM prompt to extract new field
4. No schema migration needed (NoSQL flexibility)

## Security Considerations

- **IAM Roles**: EC2 instance role provides AWS credentials automatically
- **No Hardcoded Secrets**: AWS credentials never stored in code or .env
- **S3 Access**: IAM role with S3 permissions
- **DynamoDB Access**: IAM role with DynamoDB permissions
- **Bedrock Access**: IAM role with Bedrock InvokeModel permission
- **File Upload**: Size limits (50MB) and type validation (PDF only)
- **NoSQL Injection**: Protected by boto3 parameterized queries
- **DynamoDB Encryption**: Data encrypted at rest by default
- **CORS**: Configured for production deployment
- **Security Group**: Restricted SSH access, public HTTP
- **Docker Isolation**: Application runs in isolated container

## Performance Optimization

- **OCR Fallback**: Fast path for digital PDFs
- **DynamoDB**: Single-digit millisecond latency
- **Auto-scaling**: DynamoDB scales automatically with traffic
- **Pay-per-request**: No connection pooling needed
- **Async Support**: FastAPI async endpoints (future enhancement)
- **Caching**: Can add Redis/DAX for repeated queries

## Deployment Architecture

### Current: Docker on AWS EC2

**Components:**
- **EC2 Instance**: t3.medium (2 vCPU, 4GB RAM)
- **Docker Container**: FastAPI application
- **IAM Role**: Provides AWS credentials automatically
- **Security Group**: HTTP (80), SSH (22)
- **Region**: eu-central-1 (Frankfurt)

**Deployment Process:**
1. Clone repository on EC2
2. Run `ec2-docker-setup.sh` (one-time Docker installation)
3. Configure `.env` file (empty AWS credentials for IAM role)
4. Run `ec2-docker-deploy.sh` (build and start container)
5. Application runs on port 80

**Benefits:**
- ✅ Simple deployment with Docker
- ✅ No credential management (IAM role)
- ✅ Auto-restart on failure
- ✅ Easy updates (rebuild container)
- ✅ Isolated environment
- ✅ Consistent across environments

**Container Configuration:**
```yaml
services:
  api:
    build: .
    ports:
      - "80:8000"
    restart: unless-stopped
    env_file: .env
    healthcheck:
      test: curl -f http://localhost:8000/health
      interval: 30s
```

### Alternative Deployment Options

**AWS ECS/Fargate** (Future consideration):
- Fully managed container orchestration
- Auto-scaling based on load
- No EC2 management
- Higher cost but more scalable

**AWS Lambda** (Not recommended for this use case):
- ❌ 15-minute timeout limit
- ❌ Cold start delays
- ❌ Complex for OCR/LLM processing
- ✅ Pay per request
- ✅ Auto-scaling

## Monitoring & Logging

Future enhancements:
- **Logging**: Structured logging with Python logging
- **Metrics**: Prometheus + Grafana
- **Tracing**: OpenTelemetry
- **Alerts**: Error rate, processing time, API availability

## Next Phase: Document Linking

The current implementation focuses on extraction. Phase 2 will add:

1. **Similarity Matching**: Link documents across Y→Z→A stages
2. **Fuzzy Matching**: Handle varying reference numbers
3. **Classification**: Prioritize by urgency and consequences
4. **Timeline View**: Show debt journey progression
