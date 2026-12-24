#!/bin/bash
# Vervium CloudAI - Serverless Deployment Script
# Deploy Flask application to AWS Lambda

set -e

echo "============================================"
echo "Vervium CloudAI - Serverless Deployment"
echo "============================================"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Check AWS credentials
echo "Checking AWS credentials..."
if ! aws sts get-caller-identity &>/dev/null; then
    print_error "AWS credentials not configured"
    echo ""
    echo "Please configure AWS CLI:"
    echo "  aws configure"
    echo ""
    echo "You'll need:"
    echo "  - AWS Access Key ID"
    echo "  - AWS Secret Access Key"
    echo "  - Default region (e.g., us-east-1)"
    echo ""
    exit 1
fi
print_status "AWS credentials configured"

# Get AWS account info
AWS_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
AWS_REGION=$(aws configure get region)
print_status "AWS Account: $AWS_ACCOUNT"
print_status "AWS Region: $AWS_REGION"
echo ""

# Check if Node.js is installed
if ! command -v node &>/dev/null; then
    print_error "Node.js not found"
    echo ""
    echo "Install Node.js:"
    echo "  brew install node"
    echo ""
    exit 1
fi
print_status "Node.js installed: $(node --version)"

# Check if Serverless Framework is installed
if ! command -v serverless &>/dev/null; then
    print_warning "Serverless Framework not found. Installing..."
    npm install -g serverless
    print_status "Serverless Framework installed"
fi
print_status "Serverless Framework: $(serverless --version | head -1)"
echo ""

# Check if plugins are installed
if [ ! -d "node_modules" ]; then
    print_warning "Installing Serverless plugins..."
    npm init -y
    npm install --save-dev serverless-python-requirements serverless-wsgi
    print_status "Plugins installed"
fi
echo ""

# Validate serverless.yml
echo "Validating configuration..."
if [ ! -f "serverless.yml" ]; then
    print_error "serverless.yml not found"
    exit 1
fi
print_status "serverless.yml found"

if [ ! -f "wsgi_handler.py" ]; then
    print_error "wsgi_handler.py not found"
    exit 1
fi
print_status "wsgi_handler.py found"

if [ ! -f "app.py" ]; then
    print_error "app.py not found"
    exit 1
fi
print_status "app.py found"

if [ ! -f "requirements.txt" ]; then
    print_error "requirements.txt not found"
    exit 1
fi
print_status "requirements.txt found"
echo ""

# Ask for deployment stage
read -p "Deploy to which stage? (dev/staging/prod) [dev]: " STAGE
STAGE=${STAGE:-dev}
echo ""

# Deploy
echo "Deploying to AWS Lambda (stage: $STAGE)..."
echo ""
serverless deploy --stage $STAGE

echo ""
echo "============================================"
print_status "Deployment Complete!"
echo "============================================"
echo ""

# Get endpoint
ENDPOINT=$(serverless info --stage $STAGE | grep "endpoint:" | awk '{print $2}')

if [ -n "$ENDPOINT" ]; then
    echo "API Endpoint:"
    echo "  $ENDPOINT"
    echo ""
    echo "Test your API:"
    echo "  curl $ENDPOINT/api/health"
    echo ""
    echo "  curl -X POST $ENDPOINT/api/analyze \\"
    echo "    -H 'Content-Type: application/json' \\"
    echo "    -d '{\"text\":\"Hello Serverless!\"}'"
    echo ""
else
    echo "Run 'serverless info --stage $STAGE' to get your endpoint"
fi

echo "View logs:"
echo "  serverless logs -f app --stage $STAGE -t"
echo ""
echo "Update deployment:"
echo "  serverless deploy --stage $STAGE"
echo ""
echo "Remove deployment:"
echo "  serverless remove --stage $STAGE"
echo ""
