# Project Summary: Debt Collection Document Extraction API

## 🎯 Project Goal

Build an AI-powered FastAPI application to extract structured data from German debt collection letters, digitizing paper documents into a machine-readable format for debt counselors.

## 📊 Business Context

### The Debt Journey
- **X (Debtor)** → **Y (Original Creditor)** → **Z (Collection Agency)** → **A (Government)**
- Each stage adds fees and uses different reference numbers
- Critical challenge: Linking related documents across stages

### Target Users
- Debt counselors (like Kai from Caritas)
- Need structured data for insolvency applications
- Require Excel exports for existing workflows

## ✅ What We Built (Phase 1)

### Core Features
1. **PDF Upload API** - Accept debt collection letters
2. **OCR Processing** - Extract text from digital and scanned PDFs
3. **AI Extraction** - Use AWS Bedrock (Amazon Nova Pro) to extract structured data
4. **S3 Storage** - Store original documents
5. **DynamoDB** - Serverless, scalable NoSQL database
6. **Case Management** - Organize letters by customer cases
7. **Excel/CSV Export** - Generate counselor-friendly reports

### Extracted Data Schema
- Original Creditor (name + full address)
- Current Agency (name + full address)
- Letter Date
- Letter Type (Warning, Invoice, Payment Reminder, etc.)
- Amount
- Reference Codes (Aktenzeichen)
- Status (Active/Superseded)
- PDF Link

## 🏗️ Technical Architecture

### Technology Stack
- **Backend**: FastAPI (Python 3.11+)
- **Database**: AWS DynamoDB (NoSQL, serverless)
- **OCR**: PyMuPDF + Tesseract
- **LLM**: AWS Bedrock (Amazon Nova Pro v1)
- **Storage**: AWS S3
- **Export**: Pandas + OpenPyXL
- **Deployment**: Docker on AWS EC2

### Key Design Decisions

#### 1. AWS Bedrock Integration
- Uses Amazon Nova Pro v1 for extraction
- IAM role-based authentication (no API keys)
- Excellent performance with German text
- Cost-effective and scalable

#### 2. OCR Fallback Chain
- Try PyMuPDF first (fast for digital PDFs)
- Fall back to Tesseract OCR (for scanned documents)
- Supports German language

#### 3. Serverless Architecture
- DynamoDB for auto-scaling storage
- S3 for document archival
- Bedrock for AI processing
- No database servers to manage
- Pay only for what you use

## 📁 Project Structure

```
.
├── app/
│   ├── main.py              # FastAPI application & endpoints
│   ├── models.py            # Data models
│   ├── schemas.py           # Pydantic validation schemas
│   ├── config.py            # Configuration management
│   └── services/
│       ├── ocr.py           # OCR extraction service
│       ├── storage.py       # S3 storage service
│       ├── dynamodb_service.py  # DynamoDB operations
│       ├── case_service.py      # Case management
│       ├── llm_base.py      # LLM abstract base class
│       ├── llm_bedrock.py   # AWS Bedrock implementation
│       ├── llm_factory.py   # LLM provider factory
│       └── export.py        # CSV/Excel export service
├── requirements.txt         # Python dependencies
├── docker-compose.yml       # Docker orchestration
├── Dockerfile              # Container definition
├── .env.example            # Environment template
├── create-dynamodb-tables.sh # DynamoDB table creation
├── ec2-docker-setup.sh     # EC2 Docker setup
├── ec2-docker-deploy.sh    # EC2 deployment script
├── test_api.py             # API testing script
├── README.md               # Full documentation
├── QUICK_START.md          # 5-minute setup guide
├── ARCHITECTURE.md         # Technical architecture
├── EC2_DOCKER_GUIDE.md     # EC2 deployment guide
└── API_EXAMPLES.md         # Usage examples
```

## 🚀 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | API health check |
| POST | `/api/extract` | Upload & extract document |
| POST | `/api/cases` | Create a new case |
| GET | `/api/cases` | List all cases |
| GET | `/api/cases/{id}` | Get case details |
| GET | `/api/cases/{id}/letters` | Get letters for a case |
| GET | `/api/letters` | List all letters |
| GET | `/api/cases/{id}/export/csv` | Export case to CSV |
| GET | `/api/cases/{id}/export/excel` | Export case to Excel |

## 🔄 Data Flow

```
1. Client uploads PDF
2. API validates file
3. Upload to S3 (for archival)
4. OCR extracts text
5. Bedrock extracts structured data
6. Save to DynamoDB
7. Return JSON response
```

## 🎨 Design Patterns Used

1. **Factory Pattern** - LLM service creation
2. **Strategy Pattern** - OCR fallback chain
3. **Repository Pattern** - Database access
4. **Dependency Injection** - FastAPI dependencies
5. **Service Layer** - Business logic separation

## 🔐 Security Features

- Environment-based configuration
- IAM roles for AWS authentication (no hardcoded credentials)
- S3 presigned URLs for secure access
- DynamoDB encryption at rest
- NoSQL injection protection via boto3
- File type validation
- Input validation with Pydantic

## 📈 Scalability Considerations

- **Horizontal Scaling**: Stateless API design
- **Database**: DynamoDB auto-scales with traffic
- **Storage**: S3 for unlimited document storage
- **Serverless**: No database server management
- **Pay-per-request**: Cost-effective for variable workloads
- **Caching**: Can add Redis/DAX for performance

## 🧪 Testing

- Interactive API docs at `/docs`
- Test script: `test_api.py`
- Docker-based testing environment
- Sample data processing

## 📦 Deployment Options

### Local Development
```bash
uvicorn app.main:app --reload
```

### Docker
```bash
docker-compose up -d
```

### Cloud Platforms
- **AWS EC2 + Docker** (Current): Simple deployment with IAM roles
- AWS ECS/Fargate: Fully managed container orchestration
- AWS Lambda: Serverless functions (requires refactoring)
- Google Cloud: Cloud Run (requires AWS credentials for DynamoDB)
- Azure: App Service (requires AWS credentials for DynamoDB)

## 🎯 Success Metrics

1. **Accuracy**: LLM extraction accuracy > 95%
2. **Speed**: Process document in < 10 seconds
3. **Reliability**: 99% uptime
4. **Usability**: Counselors can use Excel exports directly

## 🔮 Future Enhancements (Phase 2)

### Document Linking
- Match related documents across Y→Z→A stages
- Fuzzy matching on amounts and company names
- Timeline view of debt journey

### Classification & Prioritization
- Categorize debt types (fines, shopping, mandatory)
- Priority scoring based on consequences
- Alert for high-risk debts

### Advanced Features
- Batch processing endpoint
- Web UI for counselors
- Authentication & authorization
- Multi-tenant support
- Real-time status updates
- Email notifications

### AI Improvements
- Fine-tune model on German debt letters
- Multi-language support
- Confidence scores for extractions
- Human-in-the-loop validation

## 📚 Documentation

| Document | Purpose |
|----------|---------|
| README.md | Complete setup and usage guide |
| QUICK_START.md | 5-minute getting started |
| ARCHITECTURE.md | Technical deep dive |
| API_EXAMPLES.md | Code examples and usage |
| PROJECT_SUMMARY.md | This document |

## 🤝 Team Handoff

### For Developers
1. Read `QUICK_START.md` to get running
2. Review `ARCHITECTURE.md` for technical details
3. Check `API_EXAMPLES.md` for integration examples
4. Modify LLM prompt in `app/services/llm_base.py` if needed

### For DevOps
1. Set up EC2 instance with IAM role (S3, DynamoDB, Bedrock permissions)
2. Run `ec2-docker-setup.sh` for Docker installation
3. Configure environment variables from `.env.example`
4. Create DynamoDB tables with `create-dynamodb-tables.sh`
5. Deploy with `ec2-docker-deploy.sh`
6. Monitor logs with `docker-compose logs -f api`

### For Product/Business
1. Test with sample PDFs using `/docs` interface
2. Review Excel exports for data quality
3. Provide feedback on extraction accuracy
4. Identify additional fields needed
5. Prioritize Phase 2 features

## 🎓 Key Learnings

1. **Modular Design**: Easy to swap LLM providers
2. **Fallback Strategy**: OCR chain handles various PDF types
3. **German Language**: Tesseract needs language pack
4. **Structured Output**: LLM JSON mode ensures consistency
5. **Counselor Workflow**: Excel export is critical for adoption

## ⚠️ Known Limitations

1. **Single Document**: No batch processing yet
2. **No Linking**: Documents not fully connected across stages
3. **No Classification**: Priority/urgency not calculated
4. **No Auth**: Open API (add authentication for production)
5. **Sync Processing**: Could be async for better performance
6. **AWS Dependency**: Requires AWS account and services

## 🎉 Achievements

✅ Fully functional API with 9 endpoints
✅ AWS Bedrock integration (Amazon Nova Pro)
✅ Robust OCR with fallback
✅ S3 integration for document storage
✅ DynamoDB for scalable, serverless storage
✅ Case management system
✅ CSV/Excel export for counselors
✅ Docker deployment on EC2
✅ IAM role-based security
✅ Comprehensive documentation
✅ Test scripts and examples
✅ Production-ready code structure

## 📞 Support

- Check logs: `docker-compose logs api`
- Review documentation in project root
- Test with interactive docs: http://localhost:8000/docs
- Verify environment variables in `.env`

---

**Status**: Phase 1 Complete ✅
**Next**: Phase 2 - Document Linking & Classification
**Timeline**: Ready for testing with sample data
