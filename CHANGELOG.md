# Changelog

## [Unreleased] - 2024-12-08

### Fixed - 2024-12-08

#### Optional Fields for Robust Extraction
1. **Schema Updates**
   - Made `letter_date` optional in `DebtLetterExtracted` schema (was required)
   - Made `amount` optional in `DebtLetterExtracted` schema (was required)
   - Made `letter_date` optional in `DebtLetterResponse` schema (was required)
   - Made `amount` optional in `DebtLetterResponse` schema (was required)
   - Prevents validation errors when LLM cannot extract these fields from unclear documents

2. **Null Handling in API**
   - Added default value handling for `amount` field (defaults to 0.0 if None)
   - Updated total amount calculation to handle None values
   - Prevents arithmetic errors when processing letters with missing amounts

3. **DynamoDB Service Updates**
   - Fixed `letter_date` storage to properly handle None values
   - Changed from converting None to string "None" to storing actual None
   - Fixed `amount` storage to use `.get()` method for safe None handling

4. **Improved LLM Prompt**
   - Added explicit instructions to use `null` for missing information
   - Emphasized not to guess values for `letter_date` and `amount`
   - Added German keywords to look for: "Forderung", "Betrag", "Summe"
   - Clarified which fields are required vs optional

5. **Files Updated**
   - `app/schemas.py` - Made letter_date and amount optional in both extraction and response schemas
   - `app/main.py` - Added None handling for amount calculations
   - `app/services/llm_base.py` - Enhanced extraction prompt
   - `app/services/dynamodb_service.py` - Fixed None value handling in database operations

6. **Benefits**
   - System now handles poorly scanned or unclear documents gracefully
   - No more validation errors when date or amount cannot be extracted
   - Better user experience with partial data extraction
   - More robust error handling
   - Proper None storage in database instead of string "None"

## [Unreleased] - 2024-01-15

### Changed - 2024-01-15

#### Bedrock Model ID Update
1. **Updated AWS Account**
   - Changed Bedrock model ARN to new AWS account
   - Old: `arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0`
   - New: `arn:aws:bedrock:eu-central-1:915432554312:inference-profile/eu.amazon.nova-pro-v1:0`

2. **Files Updated**
   - `.env` - Updated BEDROCK_MODEL_ID
   - `.env.example` - Updated default model ID
   - `.env.ec2` - Updated EC2 example configuration
   - `app/config.py` - Updated default model ID in settings

3. **Action Required**
   - Update `.env` file on EC2 instance with new model ID
   - Restart Docker container: `./ec2-docker-deploy.sh`
   - Ensure IAM role has access to new account's Bedrock resources

#### Docker Deployment on EC2 (Major Update)
1. **Deployment Architecture**
   - Migrated from Lambda to Docker containers on EC2
   - Simplified deployment with docker-compose
   - Single command deployment: `./ec2-docker-deploy.sh`
   - Auto-restart on failure with health checks
   - Application runs on port 80 (HTTP)

2. **IAM Role Integration**
   - EC2 uses IAM instance role for AWS credentials
   - No hardcoded credentials in .env file
   - Automatic credential rotation
   - Enhanced security with no exposed secrets

3. **Deployment Files Added**
   - `docker-compose.prod.yml` - Production Docker configuration
   - `ec2-docker-setup.sh` - One-time Docker installation on EC2
   - `ec2-docker-deploy.sh` - Application deployment script
   - `test-docker-local.sh` - Local Docker testing script
   - `.env.ec2` - Example environment file for EC2 with IAM role
   - `EC2_DOCKER_GUIDE.md` - Complete Docker deployment guide
   - `EC2_IAM_SETUP.md` - IAM role setup instructions

4. **Removed Files (Cleanup)**
   - Removed Lambda deployment files:
     - `lambda_handler.py`
     - `lambda_handlers.py`
     - `requirements-lambda.txt`
     - `deploy-lambda.sh`
     - `template.yaml`
     - `template-complete.yaml`
     - `samconfig.toml`
     - `LAMBDA_DEPLOYMENT.md`
     - `LAMBDA_DEPLOYMENT_GUIDE.md`
     - `LAMBDA_QUICK_START.md`
   - Removed non-Docker EC2 files:
     - `ec2-setup.sh`
     - `ec2-deploy.sh`
     - `ec2-quick-deploy.sh`
     - `EC2_DEPLOYMENT.md`

5. **Architecture Updates**
   - Updated `ARCHITECTURE.md` with Docker deployment diagram
   - Documented DynamoDB schema
   - Added IAM role security model
   - Removed SQLite references
   - Added deployment best practices

#### AWS Bedrock Configuration Update
1. **Model ID Configuration**
   - Updated Bedrock model to use Amazon Nova Pro inference profile
   - Changed from `us-east-1` to `eu-central-1` region
   - Model ARN: `arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0`

2. **Configuration Files Updated**
   - Added `BEDROCK_MODEL_ID` environment variable to `.env`
   - Added `BEDROCK_MODEL_ID` setting to `app/config.py`
   - Updated `app/services/llm_bedrock.py` to use configurable model ID
   - Updated `.env.example` with new model configuration

3. **Benefits**
   - Configurable model selection without code changes
   - Regional optimization for EU deployments
   - Using inference profile for better availability
   - No timeout limits (unlike Lambda's 15-minute limit)
   - Better for long-running OCR/LLM tasks

### Added - Case Management System

#### New Features
1. **Case Management**
   - Create, read, update, and delete debt collection cases
   - Link multiple letters to a single customer case
   - Track letter count and total debt amount per case
   - Assign debt counselors to cases
   - Case status management (active, in_progress, resolved, closed)

2. **DynamoDB Integration**
   - Replaced SQLite with DynamoDB for scalable storage
   - Two tables: `debt-letters` and `debt-cases`
   - Support for local DynamoDB for development
   - Automatic table creation for local development

3. **Case-Specific Export**
   - Export letters by case ID in CSV format
   - Export letters by case ID in Excel format
   - Automatic filename generation with case ID and customer name
   - Security: No global export of all letters allowed

#### New API Endpoints

**Case Management:**
- `POST /api/cases` - Create a new case
- `GET /api/cases` - List all cases (with pagination)
- `GET /api/cases/{case_id}` - Get specific case details
- `GET /api/cases/{case_id}/letters` - Get all letters for a case
- `PUT /api/cases/{case_id}` - Update case information
- `DELETE /api/cases/{case_id}` - Delete a case

**Export:**
- `GET /api/cases/{case_id}/export/csv` - Export case letters to CSV
- `GET /api/cases/{case_id}/export/excel` - Export case letters to Excel

**Updated:**
- `POST /api/extract` - Now accepts optional `case_id` form parameter to link letters to cases

#### New Services
- `app/services/case_service.py` - Case management operations
- `app/services/dynamodb_service.py` - DynamoDB operations for letters
- Updated `app/services/export.py` - Added CSV export support

#### New Schemas
- `CaseCreateRequest` - Request schema for creating cases
- `CaseResponse` - Response schema for case data
- `CaseUpdateRequest` - Request schema for updating cases

#### Configuration Updates
- Added `DYNAMODB_TABLE` - Table name for letters
- Added `DYNAMODB_CASE_TABLE` - Table name for cases
- Added `USE_LOCAL_DYNAMODB` - Flag for local development
- Added `DYNAMODB_ENDPOINT` - Endpoint for local DynamoDB
- Updated all settings to use uppercase naming convention

### Changed

1. **Database Migration**
   - Migrated from SQLite to DynamoDB
   - Letters now include `case_id` field for linking
   - Removed SQLAlchemy dependencies from main application

2. **Export Functionality**
   - Removed global export endpoints for security
   - All exports now require a case ID
   - Added CSV format support alongside Excel
   - Improved filename generation with case and customer info

3. **Configuration**
   - Standardized all settings to uppercase (e.g., `AWS_REGION` instead of `aws_region`)
   - Updated all service files to use new configuration format

### Fixed

1. **Lambda Handler**
   - Fixed DynamoDB initialization to use lazy loading
   - Prevents boto3 errors during test imports
   - Updated tests to mock `get_dynamodb_table()` function

2. **Settings Access**
   - Fixed all service files to use uppercase settings attributes
   - Consistent configuration access across all modules

### Documentation

#### New Documentation Files
- `CASE_MANAGEMENT.md` - Complete guide to case management API
- `EXPORT_API.md` - Detailed export API documentation
- `test_case_export.py` - Test script for case management workflow

#### Updated Documentation
- `.env.example` - Added DynamoDB configuration variables
- `README.md` - Updated with new features and endpoints

### Testing

1. **Unit Tests**
   - Added 23 comprehensive unit tests
   - Tests for Lambda handlers, services, and error scenarios
   - All tests passing successfully

2. **Test Coverage**
   - Lambda handler functions (single/multiple letters)
   - List and get letter endpoints
   - Error handling (OCR failures, storage errors, invalid PDFs)
   - CORS headers validation
   - OCR service with PyMuPDF and Tesseract fallback
   - LLM factory for multiple providers
   - Storage service S3 integration
   - JSON parsing utilities

### Migration Guide (Historical)

#### From SQLite to DynamoDB (Completed)

**Environment Variables to Add:**
```bash
DYNAMODB_TABLE=debt-letters
DYNAMODB_CASE_TABLE=debt-cases
USE_LOCAL_DYNAMODB=false  # Set to true for local development
DYNAMODB_ENDPOINT=http://localhost:8000  # For local DynamoDB
```

**AWS Permissions Required:**
- `dynamodb:PutItem`
- `dynamodb:GetItem`
- `dynamodb:Scan`
- `dynamodb:UpdateItem`
- `dynamodb:DeleteItem`
- `dynamodb:CreateTable` (for local development only)

**Breaking Changes:**
- Letter IDs changed from integer to string format
- Export endpoints now require case ID
- Global export endpoints removed
- Configuration variables now use uppercase

### Deployment Notes

1. **DynamoDB Tables**
   - Tables are auto-created in local development mode
   - For production, create tables manually or use CloudFormation/SAM template
   - Recommended billing mode: PAY_PER_REQUEST for variable workloads

2. **Backward Compatibility**
   - Letters can still be uploaded without a case_id
   - Existing letter retrieval endpoints unchanged
   - Legacy SQLite database configuration kept for reference

3. **Performance Considerations**
   - DynamoDB provides better scalability with auto-scaling
   - Single-digit millisecond latency
   - Pagination supported for large datasets
   - Pay-per-request billing mode for cost efficiency

### Security Improvements

1. **Data Privacy**
   - Export restricted to case-specific data only
   - No global data export capability
   - Case validation before export

2. **Recommendations for Production**
   - Implement authentication/authorization
   - Add audit logging for export operations
   - Use IAM roles instead of access keys
   - Enable DynamoDB encryption at rest
   - Implement rate limiting

### Known Issues

None at this time.

### Future Enhancements

- [ ] Add authentication and authorization
- [ ] Implement audit logging
- [ ] Add DynamoDB Global Secondary Indexes for better query performance
- [ ] Support for bulk case creation
- [ ] Email notifications for case updates
- [ ] Advanced filtering and search capabilities
- [ ] Dashboard for case statistics
- [ ] Multi-language support for exports
