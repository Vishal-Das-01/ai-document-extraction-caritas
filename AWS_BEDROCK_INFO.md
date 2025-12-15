# AWS Bedrock for Document Extraction

## Why Use AWS Bedrock?

AWS Bedrock is now configured and offers several advantages:

### ✅ Benefits

1. **No Rate Limits Issues** - Enterprise-grade infrastructure
2. **Uses Your Existing AWS Credentials** - No separate API key needed
3. **Pay-as-you-go** - Only pay for what you use
4. **High Performance** - Claude 3.5 Sonnet is excellent for structured extraction
5. **Same Region as S3** - Lower latency, data stays in your AWS region
6. **Enterprise Support** - AWS support if needed

### 💰 Pricing

**Amazon Nova Pro on Bedrock:**
- Input: $0.80 per 1M tokens
- Output: $3.20 per 1M tokens

**Typical debt letter extraction:**
- ~2,000 input tokens (letter text + prompt)
- ~500 output tokens (structured JSON)
- **Cost per document: ~$0.003** (less than 1 cent)

**Much more cost-effective than Claude or GPT-4!**

### 🆚 Comparison

| Feature | External APIs | AWS Bedrock (Nova Pro) |
|---------|---------------|------------------------|
| Rate Limits | Varies (often limited) | No practical limit |
| Cost | Varies | ~$0.003/document |
| Reliability | Depends on provider | Enterprise-grade |
| Setup | API keys required | IAM role (no keys) |
| Data Location | External servers | Your AWS region |
| Support | Varies | AWS Enterprise |
| German Language | Varies | Excellent |

## Current Configuration

The app is now using:
- **Model**: Amazon Nova Pro v1 (Inference Profile)
- **Model ID**: `arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0`
- **Region**: `eu-central-1` (same as your S3 and DynamoDB)
- **Authentication**: IAM role (EC2) or AWS credentials

## Setup Requirements

### 1. Enable Bedrock in AWS Console

1. Go to AWS Console → Bedrock
2. Navigate to "Model access"
3. Click "Enable specific models"
4. Enable: **Amazon Nova Pro**
5. Wait for approval (usually instant)

### 2. Verify IAM Permissions

Your IAM role or user needs these permissions:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "bedrock:InvokeModel"
      ],
      "Resource": [
        "arn:aws:bedrock:*::foundation-model/amazon.nova-*",
        "arn:aws:bedrock:*:*:inference-profile/*"
      ]
    }
  ]
}
```

## Testing

The API is already configured to use Bedrock. Just upload a PDF at:
- http://localhost:8000/docs

## Switching Between Providers

Update `.env` file:

```bash
# Use AWS Bedrock (recommended)
LLM_PROVIDER=bedrock

# Or use Gemini
LLM_PROVIDER=gemini

# Or use OpenAI
LLM_PROVIDER=openai
```

Then restart the server.

## Available Bedrock Models

You can change the model in `.env`:

```bash
# Current (recommended - best price/performance)
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-pro-v1:0

# Alternatives:
# Amazon Nova Lite (faster, cheaper)
BEDROCK_MODEL_ID=arn:aws:bedrock:eu-central-1:870661253996:inference-profile/eu.amazon.nova-lite-v1:0

# Claude 3.5 Sonnet (more expensive but very capable)
BEDROCK_MODEL_ID=anthropic.claude-3-5-sonnet-20241022-v2:0
```

## Monitoring Costs

Track your Bedrock usage:
- AWS Console → Bedrock → Usage
- CloudWatch metrics
- AWS Cost Explorer

## Recommendations

For production with debt collection documents:

1. ✅ **Use AWS Bedrock** - No rate limits, reliable, cost-effective
2. Set up CloudWatch alarms for cost monitoring
3. Enable AWS CloudTrail for audit logs
4. Consider AWS Lambda for serverless deployment

## Troubleshooting

### "Model not found" error
- Enable the model in AWS Console → Bedrock → Model access

### "Access denied" error
- Check IAM permissions for `bedrock:InvokeModel`
- Verify AWS credentials in `.env`

### "Region not supported" error
- Bedrock is available in: us-east-1, us-west-2, eu-central-1, ap-southeast-1, etc.
- Update `AWS_REGION` in `.env` if needed
