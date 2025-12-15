# Google Gemini API Rate Limits

## Current Configuration

The application is configured to use **Gemini 1.5 Flash** which has better rate limits than the experimental 2.0 version.

## Free Tier Limits

Google Gemini API free tier has the following limits:

- **Requests per minute**: 15 requests/min
- **Requests per day**: 1,500 requests/day
- **Tokens per minute**: 1 million tokens/min

## Retry Logic

The application includes automatic retry logic:
- **3 retry attempts** with exponential backoff
- **Initial delay**: 5 seconds
- **Backoff multiplier**: 2x (5s → 10s → 20s)

## If You Hit Rate Limits

### Option 1: Wait (Recommended for Free Tier)
Rate limits reset after 1 minute. Simply wait and try again.

### Option 2: Upgrade Gemini API
Get higher limits by upgrading at: https://ai.google.dev/pricing

**Pay-as-you-go pricing:**
- Gemini 1.5 Flash: $0.075 per 1M input tokens
- Much higher rate limits (1000+ requests/min)

### Option 3: Switch to Another Provider

Update `.env` file:

**OpenAI:**
```bash
LLM_PROVIDER=openai
OPENAI_API_KEY=sk-your-key-here
```

**Anthropic:**
```bash
LLM_PROVIDER=anthropic
ANTHROPIC_API_KEY=your-key-here
```

## Best Practices

1. **Batch Processing**: Process documents in batches with delays between them
2. **Off-Peak Hours**: Use the API during off-peak hours for better availability
3. **Monitor Usage**: Check your usage at https://ai.dev/usage
4. **Cache Results**: The app stores extracted data in DynamoDB, so you don't need to re-process

## Error Messages

### "429 Quota exceeded"
- **Cause**: Too many requests in a short time
- **Solution**: Wait 60 seconds and try again

### "Rate limit exceeded"
- **Cause**: Hit the per-minute limit
- **Solution**: The app will automatically retry with backoff

## Monitoring Your Usage

Check your current Gemini API usage:
- Dashboard: https://ai.dev/usage
- Rate limits: https://ai.google.dev/gemini-api/docs/rate-limits

## Production Recommendations

For production use with multiple users:

1. **Upgrade to paid tier** for higher limits
2. **Implement queue system** for batch processing
3. **Add caching layer** to avoid re-processing
4. **Monitor API costs** regularly
5. **Set up alerts** for quota warnings
