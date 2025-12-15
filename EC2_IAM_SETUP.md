# EC2 IAM Role Setup Guide

When deploying on EC2, use IAM roles instead of hardcoded credentials for better security.

## Step 1: Create IAM Role (One-time setup)

### Via AWS Console:

1. **Go to IAM Console**
   - Navigate to: IAM → Roles → Create role

2. **Select Trusted Entity**
   - Choose: **AWS service**
   - Use case: **EC2**
   - Click: **Next**

3. **Add Permissions**
   - Search and select these policies:
     - ✅ `AmazonS3FullAccess`
     - ✅ `AmazonDynamoDBFullAccess`
     - ✅ `AmazonBedrockFullAccess`
   - Click: **Next**

4. **Name the Role**
   - Role name: `DebtCollectionAPIRole`
   - Description: `IAM role for Debt Collection API EC2 instance`
   - Click: **Create role**

### Via AWS CLI:

```bash
# Create trust policy file
cat > trust-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

# Create the role
aws iam create-role \
  --role-name DebtCollectionAPIRole \
  --assume-role-policy-document file://trust-policy.json

# Attach policies
aws iam attach-role-policy \
  --role-name DebtCollectionAPIRole \
  --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess

aws iam attach-role-policy \
  --role-name DebtCollectionAPIRole \
  --policy-arn arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess

aws iam attach-role-policy \
  --role-name DebtCollectionAPIRole \
  --policy-arn arn:aws:iam::aws:policy/AmazonBedrockFullAccess

# Create instance profile
aws iam create-instance-profile \
  --instance-profile-name DebtCollectionAPIRole

# Add role to instance profile
aws iam add-role-to-instance-profile \
  --instance-profile-name DebtCollectionAPIRole \
  --role-name DebtCollectionAPIRole
```

## Step 2: Attach IAM Role to EC2 Instance

### Via AWS Console:

1. **Go to EC2 Console**
   - Navigate to: EC2 → Instances

2. **Select Your Instance**
   - Find your `debt-collection-api` instance

3. **Attach IAM Role**
   - Click: **Actions** → **Security** → **Modify IAM role**
   - Select: `DebtCollectionAPIRole`
   - Click: **Update IAM role**

### Via AWS CLI:

```bash
# Get your instance ID
INSTANCE_ID=$(aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=debt-collection-api" \
  --query 'Reservations[0].Instances[0].InstanceId' \
  --output text \
  --region eu-central-1)

# Attach IAM role
aws ec2 associate-iam-instance-profile \
  --instance-id $INSTANCE_ID \
  --iam-instance-profile Name=DebtCollectionAPIRole \
  --region eu-central-1
```

## Step 3: Configure .env File on EC2

**On your EC2 instance**, create `.env` file with **empty** AWS credentials:

```bash
cd /path/to/your/project
nano .env
```

**Paste this configuration:**

```bash
# LLM Configuration
LLM_PROVIDER=bedrock
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0

# AWS Configuration - Leave empty when using IAM Role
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

**Or copy the example:**
```bash
cp .env.ec2 .env
```

Save and exit: `Ctrl+X`, then `Y`, then `Enter`

## Step 4: Verify IAM Role Works

**Test AWS access from EC2:**

```bash
# Check IAM role credentials
curl http://169.254.169.254/latest/meta-data/iam/security-credentials/

# Should show: DebtCollectionAPIRole

# Get temporary credentials
curl http://169.254.169.254/latest/meta-data/iam/security-credentials/DebtCollectionAPIRole

# Test AWS CLI
aws sts get-caller-identity --region eu-central-1

# Should show your role ARN
```

**Test from Docker container:**

```bash
# After deploying with docker-compose
docker exec -it debt-collection-api aws sts get-caller-identity --region eu-central-1
```

## Step 5: Deploy Application

Now deploy normally:

```bash
chmod +x ec2-docker-deploy.sh
./ec2-docker-deploy.sh
```

The application will automatically use the IAM role credentials!

## How It Works

1. **EC2 Instance** has IAM role attached
2. **AWS SDK (boto3)** automatically detects the role
3. **Temporary credentials** are fetched from EC2 metadata service
4. **Credentials rotate** automatically (no expiration issues!)
5. **No hardcoded secrets** in your code or .env file

## Troubleshooting

### Check if IAM role is attached:

```bash
# From EC2 instance
curl http://169.254.169.254/latest/meta-data/iam/info
```

### Test S3 access:

```bash
aws s3 ls s3://aws-hackton-caritas --region eu-central-1
```

### Test DynamoDB access:

```bash
aws dynamodb list-tables --region eu-central-1
```

### Test Bedrock access:

```bash
aws bedrock list-foundation-models --region eu-central-1
```

### Check Docker container can access AWS:

```bash
docker exec -it debt-collection-api bash
# Inside container:
aws sts get-caller-identity
aws s3 ls
aws dynamodb list-tables --region eu-central-1
exit
```

### View application logs:

```bash
docker compose -f docker-compose.prod.yml logs -f
```

## Security Benefits

✅ **No hardcoded credentials** - Credentials never stored in files
✅ **Automatic rotation** - Temporary credentials refresh automatically
✅ **Least privilege** - Grant only necessary permissions
✅ **Audit trail** - All API calls logged in CloudTrail
✅ **No expiration** - Unlike session tokens, role credentials don't expire
✅ **Revocable** - Detach role to immediately revoke access

## Best Practices

1. **Use IAM roles** instead of access keys whenever possible
2. **Principle of least privilege** - Only grant necessary permissions
3. **Never commit .env** to git (already in .gitignore)
4. **Use separate roles** for dev/staging/production
5. **Enable CloudTrail** for audit logging
6. **Review permissions** regularly

## Custom IAM Policy (More Restrictive)

For production, create a custom policy with minimal permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::aws-hackton-caritas",
        "arn:aws:s3:::aws-hackton-caritas/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:PutItem",
        "dynamodb:GetItem",
        "dynamodb:UpdateItem",
        "dynamodb:DeleteItem",
        "dynamodb:Scan",
        "dynamodb:Query"
      ],
      "Resource": [
        "arn:aws:dynamodb:eu-central-1:*:table/debt-letters",
        "arn:aws:dynamodb:eu-central-1:*:table/debt-cases"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel"
      ],
      "Resource": "arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0"
    }
  ]
}
```

Save as `debt-collection-policy.json` and create:

```bash
aws iam create-policy \
  --policy-name DebtCollectionAPIPolicy \
  --policy-document file://debt-collection-policy.json

# Attach to role
aws iam attach-role-policy \
  --role-name DebtCollectionAPIRole \
  --policy-arn arn:aws:iam::YOUR_ACCOUNT_ID:policy/DebtCollectionAPIPolicy
```

## Summary

✅ Create IAM role with necessary permissions
✅ Attach role to EC2 instance
✅ Leave AWS credentials empty in .env
✅ Deploy application
✅ Boto3 automatically uses IAM role credentials

No more expired tokens or hardcoded secrets! 🎉
