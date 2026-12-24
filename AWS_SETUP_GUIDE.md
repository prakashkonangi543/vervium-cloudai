# AWS Setup Guide for Serverless Deployment

## Current Status

✅ **Installed:**
- Node.js v26.15.1
- npm v11.21.3
- AWS CLI v2.44.5

⚠️ **Need to Configure:**
- AWS credentials (Access Key ID and Secret Access Key)

---

## Step 1: Get AWS Credentials

### Option A: If You Already Have an AWS Account

1. **Go to AWS IAM Console:**
   ```
   https://console.aws.amazon.com/iam/
   ```

2. **Click "Users" in the left sidebar**

3. **Click on your username** (or create a new user if needed)

4. **Click "Security credentials" tab**

5. **Scroll to "Access keys" section**

6. **Click "Create access key"**
   - Choose use case: "Command Line Interface (CLI)"
   - Check the acknowledgement box
   - Click "Next"
   - Add description (optional): "Serverless deployment"
   - Click "Create access key"

7. **IMPORTANT: Copy both keys NOW**
   - Access key ID: `AKIA...` (20 characters)
   - Secret access key: `wJalr...` (40 characters)
   - **Secret key shown only once!** Download CSV or copy immediately

### Option B: If You Need to Create an AWS Account

1. **Sign up for AWS Free Tier:**
   ```
   https://aws.amazon.com/free/
   ```

2. **Click "Create a Free Account"**

3. **Follow the registration:**
   - Email address
   - Password
   - AWS account name
   - Contact information
   - Payment method (required but won't be charged in free tier)
   - Phone verification

4. **Choose Support Plan:**
   - Select "Basic support - Free"

5. **Wait for account activation** (a few minutes)

6. **Follow "Option A" above to create access keys**

---

## Step 2: Configure AWS CLI

Once you have your Access Key ID and Secret Access Key:

```bash
# Run this command
aws configure

# You'll be prompted:
AWS Access Key ID [None]: PASTE_YOUR_ACCESS_KEY_ID_HERE
AWS Secret Access Key [None]: PASTE_YOUR_SECRET_KEY_HERE
Default region name [None]: us-east-1
Default output format [None]: json
```

**Example:**
```bash
aws configure
AWS Access Key ID [None]: AKIAIOSFODNN7EXAMPLE
AWS Secret Access Key [None]: wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
Default region name [None]: us-east-1
Default output format [None]: json
```

---

## Step 3: Verify Configuration

```bash
# Test your credentials
aws sts get-caller-identity
```

**Expected output:**
```json
{
    "UserId": "AIDAXXXXXXXXXXXXXXX",
    "Account": "123456789012",
    "Arn": "arn:aws:iam::123456789012:user/YourUsername"
}
```

If you see this, your credentials are configured correctly! ✅

---

## Step 4: Deploy to AWS Lambda

After AWS credentials are configured:

```bash
cd /Users/prakash/learning/tutorial

# Run deployment script
./deploy-serverless.sh
```

The script will:
1. ✅ Check AWS credentials
2. ✅ Install Serverless Framework
3. ✅ Install required plugins
4. ✅ Deploy your Flask app to AWS Lambda
5. ✅ Create API Gateway endpoint
6. ✅ Show your API URL

**Deployment time:** ~5 minutes

---

## What Gets Deployed

```
Your Flask App
     ↓
AWS Lambda Function (vervium-cloudai-dev-app)
     ↓
API Gateway (REST API)
     ↓
Your API URL: https://xxxxxxxxxx.execute-api.us-east-1.amazonaws.com/dev
```

---

## Cost

**AWS Free Tier (12 months):**
- 1 million requests per month: **FREE**
- 400,000 GB-seconds compute: **FREE**

**After Free Tier:**
- $0.20 per 1 million requests
- Very cheap for typical usage

**Your app will likely cost $0/month!** 🎉

---

## Troubleshooting

### "Partial credentials found"

Your AWS credentials are incomplete. Run:
```bash
aws configure
```
And enter both Access Key ID and Secret Access Key.

### "Access Denied"

Your IAM user needs these permissions:
- AWSLambdaFullAccess
- IAMFullAccess (or IAMReadOnlyAccess)
- AmazonAPIGatewayAdministrator

Add these in IAM Console → Users → Permissions.

### "Region not found"

Make sure you entered a valid region:
- `us-east-1` (N. Virginia) - Recommended
- `us-west-2` (Oregon)
- `eu-west-1` (Ireland)

---

## Quick Reference

```bash
# Configure AWS
aws configure

# Verify credentials
aws sts get-caller-identity

# Deploy
./deploy-serverless.sh

# View logs
serverless logs -f app -t

# Remove deployment
serverless remove
```

---

## Next Steps

1. ✅ Get AWS credentials (above)
2. ✅ Run `aws configure`
3. ✅ Verify with `aws sts get-caller-identity`
4. ✅ Deploy with `./deploy-serverless.sh`
5. ✅ Test your API

---

## Need Help?

- **AWS Free Tier:** https://aws.amazon.com/free/
- **IAM Console:** https://console.aws.amazon.com/iam/
- **AWS Support:** https://console.aws.amazon.com/support/

---

**Ready?** Once you have AWS credentials, run:
```bash
aws configure
./deploy-serverless.sh
```

Then your app will be live! 🚀
