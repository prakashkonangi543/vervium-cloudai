# Vervium CloudAI - Serverless Quick Start

Deploy your Flask app to AWS Lambda in 10 minutes using Serverless Framework.

## What is Serverless?

**Serverless = No server management + Auto-scaling + Pay per use**

Your app runs on AWS Lambda:
- ✅ Scales automatically (0 to millions of requests)
- ✅ Pay only for actual usage
- ✅ No server maintenance
- ✅ High availability built-in
- ✅ 1 million requests FREE per month

---

## Prerequisites

1. **AWS Account** (free tier available)
   - Sign up: https://aws.amazon.com/free/

2. **Node.js** (for Serverless Framework)
   ```bash
   brew install node
   ```

3. **AWS CLI**
   ```bash
   brew install awscli
   ```

---

## Quick Deploy (5 Steps)

### Step 1: Configure AWS Credentials (2 min)

```bash
# Configure AWS CLI
aws configure

# Enter:
# AWS Access Key ID: (get from AWS Console → IAM → Users → Security credentials)
# AWS Secret Access Key: (from same place)
# Default region: us-east-1
# Default output format: json
```

**How to get AWS credentials:**
1. Go to: https://console.aws.amazon.com/iam/
2. Click "Users" → Your username
3. "Security credentials" tab
4. Click "Create access key"
5. Copy Access Key ID and Secret Access Key

### Step 2: Install Serverless Framework (1 min)

```bash
npm install -g serverless
```

### Step 3: Deploy (2 min)

```bash
cd /Users/prakash/learning/tutorial

# Run deployment script
./deploy-serverless.sh
```

The script will:
- ✅ Check AWS credentials
- ✅ Install dependencies
- ✅ Deploy to AWS Lambda
- ✅ Create API Gateway endpoint
- ✅ Show your API URL

### Step 4: Test Your API (1 min)

```bash
# Health check (replace with your endpoint)
curl https://xxxxxxxxxx.execute-api.us-east-1.amazonaws.com/dev/api/health

# Test analyze endpoint
curl -X POST https://YOUR-API-URL/dev/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello Serverless!"}'

# Test predict endpoint
curl -X POST https://YOUR-API-URL/dev/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample data"}'
```

### Step 5: Monitor (Optional)

```bash
# View real-time logs
serverless logs -f app -t

# View deployment info
serverless info
```

---

## What Gets Deployed?

```
AWS Infrastructure Created:
├── Lambda Function (vervium-cloudai-dev-app)
│   └── Runs your Flask application
├── API Gateway (REST API)
│   └── Routes HTTP requests to Lambda
├── IAM Role (execution role)
│   └── Permissions for Lambda
└── CloudWatch Log Group
    └── Application logs
```

**Your app URL:**
```
https://xxxxxxxxxx.execute-api.us-east-1.amazonaws.com/dev
```

---

## Cost Estimate

**AWS Lambda Free Tier (12 months):**
- 1 million requests per month
- 400,000 GB-seconds of compute time

**After Free Tier:**
- $0.20 per 1 million requests
- $0.0000166667 per GB-second

**Example:** 10,000 requests/day = ~$0.60/month

**Your app will likely stay FREE!** 🎉

---

## Update Your App

```bash
# Make code changes to app.py

# Redeploy
serverless deploy

# Or deploy function only (faster)
serverless deploy function -f app
```

---

## View Logs

```bash
# Real-time logs
serverless logs -f app -t

# Last 100 lines
serverless logs -f app --tail 100

# AWS Console
# CloudWatch → Log Groups → /aws/lambda/vervium-cloudai-dev-app
```

---

## Manage Deployments

```bash
# Deploy to different stages
serverless deploy --stage dev      # Development
serverless deploy --stage staging  # Staging
serverless deploy --stage prod     # Production

# View deployment info
serverless info --stage dev

# Remove deployment
serverless remove --stage dev
```

---

## Environment Variables

```bash
# Set SECRET_KEY environment variable
export SECRET_KEY="your-super-secret-key-here"

# Deploy with env var
serverless deploy
```

Or edit `serverless.yml`:
```yaml
provider:
  environment:
    SECRET_KEY: ${env:SECRET_KEY, 'dev-key'}
    DATABASE_URL: ${env:DATABASE_URL}
```

---

## Custom Domain (Optional)

```bash
# Install domain plugin
serverless plugin install -n serverless-domain-manager

# Configure domain in serverless.yml
custom:
  customDomain:
    domainName: api.yourdomain.com
    basePath: ''
    stage: ${self:provider.stage}
    createRoute53Record: true

# Create domain
serverless create_domain

# Deploy
serverless deploy
```

---

## Troubleshooting

### "AWS credentials not configured"

```bash
# Configure AWS
aws configure

# Test credentials
aws sts get-caller-identity
```

### "Command not found: serverless"

```bash
# Install Serverless Framework
npm install -g serverless

# Or use npx
npx serverless deploy
```

### "Module not found"

```bash
# Ensure all dependencies in requirements.txt
pip freeze > requirements.txt

# Redeploy
serverless deploy
```

### "Timeout"

Increase timeout in `serverless.yml`:
```yaml
provider:
  timeout: 60  # seconds
```

---

## Comparison with Other Deployments

| Method | Setup Time | Cost | Scaling | Maintenance |
|--------|------------|------|---------|-------------|
| **Serverless** | ⏱️ 10 min | 💰 $0-5/mo | ♾️ Automatic | 🔧 None |
| **AWS EC2** | ⏱️ 30 min | 💰 $10+/mo | 📊 Manual | 🔧 High |
| **Kubernetes** | ⏱️ 60 min | 💰 Varies | 📊 Auto | 🔧 Medium |
| **Render** | ⏱️ 15 min | 💰 $0-7/mo | 📊 Auto | 🔧 None |
| **Docker** | ⏱️ 5 min | 💰 Local | ❌ None | 🔧 Manual |

**Serverless wins for:**
- ✅ Cost (pay per use)
- ✅ Scaling (automatic)
- ✅ Maintenance (zero)
- ✅ Getting started quickly

---

## Files Created

| File | Purpose |
|------|---------|
| `serverless.yml` | Serverless Framework configuration |
| `wsgi_handler.py` | AWS Lambda handler for Flask |
| `deploy-serverless.sh` | Automated deployment script |
| `SERVERLESS_DEPLOYMENT.md` | Complete guide |
| `SERVERLESS_QUICK_START.md` | This quick start |

---

## Architecture

```
Internet
    ↓
AWS API Gateway
    ↓
AWS Lambda Function
    ├── Flask App (app.py)
    ├── WSGI Handler (wsgi_handler.py)
    └── Dependencies
    ↓
Response
```

**Benefits:**
- ⚡ Fast response times
- 🔄 Auto-scaling
- 💰 Pay per request
- 🛡️ Built-in DDoS protection
- 🌍 Global distribution

---

## Next Steps

1. ✅ **Deploy** - Run `./deploy-serverless.sh`
2. 📊 **Monitor** - View logs with `serverless logs -f app -t`
3. 🔄 **Update** - Make changes and `serverless deploy`
4. 🌐 **Custom Domain** - Set up your own domain
5. 📈 **Scale** - AWS handles it automatically!

---

## Commands Cheat Sheet

```bash
# Deploy
./deploy-serverless.sh
# or
serverless deploy

# Update function only (faster)
serverless deploy function -f app

# View info
serverless info

# View logs
serverless logs -f app -t

# Test locally (requires serverless-offline)
serverless offline

# Remove deployment
serverless remove

# Different stages
serverless deploy --stage prod
serverless deploy --stage staging
```

---

## AWS Console

After deployment, check AWS Console:

1. **Lambda Functions**
   - https://console.aws.amazon.com/lambda/
   - See your function: `vervium-cloudai-dev-app`

2. **API Gateway**
   - https://console.aws.amazon.com/apigateway/
   - See your API endpoints

3. **CloudWatch Logs**
   - https://console.aws.amazon.com/cloudwatch/
   - View application logs

---

## Resources

- **Serverless Framework**: https://www.serverless.com/framework/docs
- **AWS Lambda**: https://aws.amazon.com/lambda/
- **AWS Free Tier**: https://aws.amazon.com/free/

---

## 🚀 Ready to Deploy?

1. Get AWS credentials (2 min)
2. Run `./deploy-serverless.sh` (5 min)
3. Test your API (1 min)

**Total time: ~8 minutes to production!** ⚡

---

**Need help?** Check `SERVERLESS_DEPLOYMENT.md` for detailed guides!
