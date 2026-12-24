# Vervium CloudAI - Serverless Deployment Guide

Deploy your Vervium CloudAI Flask application to serverless platforms.

## Table of Contents
1. [What is Serverless?](#what-is-serverless)
2. [AWS Lambda + API Gateway](#aws-lambda--api-gateway)
3. [Vercel](#vercel)
4. [Netlify Functions](#netlify-functions)
5. [Google Cloud Functions](#google-cloud-functions)
6. [Azure Functions](#azure-functions)
7. [Comparison](#comparison)

---

## What is Serverless?

**Serverless** means you don't manage servers - the cloud provider handles:
- ✅ Infrastructure management
- ✅ Auto-scaling (0 to millions of requests)
- ✅ Pay per execution (not per hour)
- ✅ High availability built-in
- ✅ Zero maintenance

**Perfect for:**
- APIs with variable traffic
- Event-driven applications
- Microservices
- Cost-effective deployments

---

## AWS Lambda + API Gateway

Deploy Flask app as Lambda function with API Gateway for HTTP routing.

### Prerequisites

```bash
# Install AWS CLI
brew install awscli

# Configure AWS credentials
aws configure
# Enter: Access Key, Secret Key, Region (us-east-1), Format (json)

# Install Serverless Framework (optional but recommended)
npm install -g serverless
```

### Method 1: Using Serverless Framework (Recommended)

#### Step 1: Install Serverless and Plugins

```bash
cd /Users/prakash/learning/tutorial

# Install Serverless Framework
npm install -g serverless

# Install Python requirements plugin
serverless plugin install -n serverless-python-requirements

# Install WSGI plugin
serverless plugin install -n serverless-wsgi
```

#### Step 2: Create serverless.yml

```yaml
# serverless.yml
service: vervium-cloudai

provider:
  name: aws
  runtime: python3.11
  region: us-east-1
  memorySize: 512
  timeout: 30
  environment:
    SECRET_KEY: ${env:SECRET_KEY, 'dev-secret-key-change-in-production'}

functions:
  app:
    handler: wsgi_handler.handler
    events:
      - http:
          path: /
          method: ANY
      - http:
          path: /{proxy+}
          method: ANY

plugins:
  - serverless-python-requirements
  - serverless-wsgi

custom:
  wsgi:
    app: app.app
    packRequirements: false
  pythonRequirements:
    dockerizePip: non-linux
    zip: true
    slim: true
```

#### Step 3: Create WSGI Handler

```python
# wsgi_handler.py
try:
    import unzip_requirements
except ImportError:
    pass

from app import app

def handler(event, context):
    """AWS Lambda handler"""
    return app(event, context)
```

#### Step 4: Deploy

```bash
# Deploy to AWS
serverless deploy

# Output will show your API endpoint:
# endpoints:
#   ANY - https://xxxxxxxxxx.execute-api.us-east-1.amazonaws.com/dev
#   ANY - https://xxxxxxxxxx.execute-api.us-east-1.amazonaws.com/dev/{proxy+}

# Test
curl https://xxxxxxxxxx.execute-api.us-east-1.amazonaws.com/dev/api/health
```

#### Step 5: Update and Redeploy

```bash
# Update function only (faster)
serverless deploy function -f app

# Full deployment
serverless deploy

# View logs
serverless logs -f app -t

# Remove deployment
serverless remove
```

### Method 2: Using Zappa (Alternative)

#### Step 1: Install Zappa

```bash
pip install zappa
```

#### Step 2: Initialize Zappa

```bash
zappa init
# Follow prompts:
# - Environment: dev
# - S3 bucket: (auto-generated)
# - AWS region: us-east-1
```

This creates `zappa_settings.json`:

```json
{
    "dev": {
        "app_function": "app.app",
        "aws_region": "us-east-1",
        "profile_name": "default",
        "project_name": "vervium-cloudai",
        "runtime": "python3.11",
        "s3_bucket": "zappa-vervium-cloudai-bucket"
    }
}
```

#### Step 3: Deploy with Zappa

```bash
# First deployment
zappa deploy dev

# Update existing deployment
zappa update dev

# View logs
zappa tail dev

# Undeploy
zappa undeploy dev
```

---

## Vercel

Perfect for Flask apps with modern deployment workflow.

### Step 1: Install Vercel CLI

```bash
npm install -g vercel
```

### Step 2: Create vercel.json

```json
{
  "version": 2,
  "builds": [
    {
      "src": "app.py",
      "use": "@vercel/python"
    }
  ],
  "routes": [
    {
      "src": "/(.*)",
      "dest": "app.py"
    }
  ]
}
```

### Step 3: Update app.py for Vercel

Vercel expects the Flask app to be named `app`:

```python
# app.py (already correct)
app = Flask(__name__)
# ... rest of your code
```

### Step 4: Deploy

```bash
# Login to Vercel
vercel login

# Deploy
vercel

# Production deployment
vercel --prod
```

### Step 5: Access

```bash
# Vercel provides URL like:
# https://vervium-cloudai-username.vercel.app

curl https://vervium-cloudai-username.vercel.app/api/health
```

---

## Netlify Functions

Deploy as Netlify serverless functions.

### Step 1: Create Netlify Configuration

```toml
# netlify.toml
[build]
  command = "pip install -r requirements.txt"
  functions = "netlify/functions"
  publish = "."

[[redirects]]
  from = "/api/*"
  to = "/.netlify/functions/api/:splat"
  status = 200

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

### Step 2: Create Function Handler

```python
# netlify/functions/api.py
from app import app
import serverless_wsgi

def handler(event, context):
    return serverless_wsgi.handle_request(app, event, context)
```

### Step 3: Install Dependencies

```bash
pip install serverless-wsgi
```

### Step 4: Deploy

```bash
# Install Netlify CLI
npm install -g netlify-cli

# Login
netlify login

# Initialize site
netlify init

# Deploy
netlify deploy --prod
```

---

## Google Cloud Functions

### Step 1: Install Google Cloud SDK

```bash
# Install gcloud CLI
brew install --cask google-cloud-sdk

# Login
gcloud auth login

# Set project
gcloud config set project YOUR_PROJECT_ID
```

### Step 2: Create main.py for Cloud Functions

```python
# main.py
import functions_framework
from app import app

@functions_framework.http
def vervium_cloudai(request):
    """HTTP Cloud Function"""
    with app.request_context(request.environ):
        return app.full_dispatch_request()
```

### Step 3: Deploy

```bash
gcloud functions deploy vervium-cloudai \
  --runtime python311 \
  --trigger-http \
  --allow-unauthenticated \
  --entry-point vervium_cloudai \
  --region us-central1

# Get URL
gcloud functions describe vervium-cloudai --region us-central1
```

---

## Azure Functions

### Step 1: Install Azure Functions Core Tools

```bash
brew tap azure/functions
brew install azure-functions-core-tools@4
```

### Step 2: Create Azure Function Project

```bash
# Create function app
func init VerviumCloudAI --python

cd VerviumCloudAI

# Create HTTP trigger
func new --name HttpTrigger --template "HTTP trigger"
```

### Step 3: Modify __init__.py

```python
# HttpTrigger/__init__.py
import azure.functions as func
from app import app as flask_app

def main(req: func.HttpRequest, context: func.Context) -> func.HttpResponse:
    return func.WsgiMiddleware(flask_app.wsgi_app).handle(req, context)
```

### Step 4: Deploy

```bash
# Login to Azure
az login

# Create resource group
az group create --name VerviumCloudAI --location eastus

# Create storage account
az storage account create --name verviumstorage --resource-group VerviumCloudAI

# Deploy
func azure functionapp publish VerviumCloudAI
```

---

## Comparison

| Platform | Setup | Cost | Performance | Best For |
|----------|-------|------|-------------|----------|
| **AWS Lambda** | ⭐⭐⭐ | $$ | ⭐⭐⭐⭐⭐ | Enterprise, flexibility |
| **Vercel** | ⭐⭐⭐⭐⭐ | $ | ⭐⭐⭐⭐ | Quick deployment |
| **Netlify** | ⭐⭐⭐⭐ | $ | ⭐⭐⭐⭐ | JAMstack, simple |
| **Google Cloud** | ⭐⭐⭐ | $$ | ⭐⭐⭐⭐⭐ | Google ecosystem |
| **Azure** | ⭐⭐⭐ | $$ | ⭐⭐⭐⭐⭐ | Microsoft ecosystem |

### Cost Comparison (Monthly)

**Free Tier:**
- AWS Lambda: 1M requests, 400K GB-seconds
- Vercel: 100 GB bandwidth, serverless executions
- Netlify: 125K requests, 100 GB bandwidth
- Google Cloud: 2M invocations
- Azure: 1M executions

**After Free Tier:**
- AWS Lambda: $0.20 per 1M requests + $0.0000166667 per GB-second
- Vercel: Pay-as-you-go or Pro plan ($20/month)
- Netlify: Pay-as-you-go or Pro plan ($19/month)
- Google Cloud: $0.40 per 1M invocations
- Azure: $0.20 per 1M executions

---

## Recommended Approach: AWS Lambda + Serverless Framework

For your Vervium CloudAI app, I recommend **AWS Lambda with Serverless Framework**:

### Why?
✅ Most flexible and powerful
✅ Best free tier (1M requests/month)
✅ Industry standard
✅ Easy scaling
✅ Full AWS ecosystem access
✅ Great tooling (Serverless Framework)

### Quick Start

```bash
# 1. Install Serverless Framework
npm install -g serverless

# 2. Create serverless.yml (provided above)

# 3. Deploy
serverless deploy

# 4. Test
curl https://YOUR-API-URL/dev/api/health

# 5. View logs
serverless logs -f app -t

# 6. Remove when done
serverless remove
```

---

## Complete AWS Lambda Setup Script

I'll create a deployment script for you:

```bash
#!/bin/bash
# deploy-serverless.sh

echo "🚀 Vervium CloudAI - Serverless Deployment"
echo ""

# Check AWS credentials
if ! aws sts get-caller-identity &>/dev/null; then
    echo "❌ AWS credentials not configured"
    echo "Run: aws configure"
    exit 1
fi

# Install Serverless Framework
if ! command -v serverless &>/dev/null; then
    echo "📦 Installing Serverless Framework..."
    npm install -g serverless
fi

# Create serverless.yml if not exists
if [ ! -f "serverless.yml" ]; then
    echo "📝 Creating serverless.yml..."
    # Copy content from above
fi

# Deploy
echo "🚀 Deploying to AWS Lambda..."
serverless deploy

echo ""
echo "✅ Deployment complete!"
echo ""
echo "Test your API:"
echo "serverless invoke -f app"
echo ""
echo "View logs:"
echo "serverless logs -f app -t"
```

---

## Testing Serverless Deployment

```bash
# Health check
curl https://YOUR-API-URL/api/health

# Analyze endpoint
curl -X POST https://YOUR-API-URL/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Serverless is awesome!"}'

# Predict endpoint
curl -X POST https://YOUR-API-URL/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample data"}'
```

---

## Monitoring and Logs

### AWS Lambda

```bash
# Real-time logs
serverless logs -f app -t

# AWS Console
# CloudWatch → Log Groups → /aws/lambda/vervium-cloudai-dev-app

# Metrics
# CloudWatch → Metrics → Lambda
```

### Vercel

```bash
# View logs
vercel logs

# Dashboard: https://vercel.com/dashboard
```

---

## Environment Variables

### AWS Lambda (serverless.yml)

```yaml
provider:
  environment:
    SECRET_KEY: ${env:SECRET_KEY}
    DATABASE_URL: ${env:DATABASE_URL}
```

### Vercel (vercel.json or CLI)

```bash
# Using CLI
vercel env add SECRET_KEY production

# Or in vercel.json
{
  "env": {
    "SECRET_KEY": "@secret-key"
  }
}
```

---

## Cold Start Optimization

```python
# app.py - Add global variables to reduce cold starts

import os

# Initialize outside handler
SECRET_KEY = os.environ.get('SECRET_KEY', 'dev-key')

# Lazy load heavy libraries
def get_ml_model():
    global _ml_model
    if '_ml_model' not in globals():
        _ml_model = load_model()
    return _ml_model
```

---

## Next Steps

1. ✅ Choose platform (AWS Lambda recommended)
2. ✅ Install tools (Serverless Framework)
3. ✅ Configure credentials (aws configure)
4. ✅ Deploy (serverless deploy)
5. ✅ Test endpoints
6. ✅ Set up monitoring
7. ✅ Configure custom domain (optional)

---

## Resources

- **Serverless Framework**: https://www.serverless.com/framework/docs
- **AWS Lambda**: https://aws.amazon.com/lambda/
- **Vercel**: https://vercel.com/docs
- **Zappa**: https://github.com/zappa/Zappa

---

**Ready to go serverless?** Choose AWS Lambda + Serverless Framework for the best experience! 🚀
