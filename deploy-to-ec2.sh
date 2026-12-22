#!/bin/bash

# Vervium CloudAI - AWS EC2 Deployment Script
# This script deploys the application to your EC2 instance

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║        Vervium CloudAI - AWS EC2 Deployment Script          ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Configuration
EC2_IP="$1"
KEY_PATH="$HOME/Downloads/verviumcloudai.pem"
EC2_USER="ec2-user"  # Default for Amazon Linux 2
PROJECT_DIR="/home/ec2-user/vervium-cloudai"

# Validate inputs
if [ -z "$EC2_IP" ]; then
    echo -e "${RED}Error: EC2 IP address required${NC}"
    echo "Usage: ./deploy-to-ec2.sh <EC2_IP_ADDRESS>"
    echo "Example: ./deploy-to-ec2.sh 54.123.456.789"
    exit 1
fi

if [ ! -f "$KEY_PATH" ]; then
    echo -e "${RED}Error: Key pair file not found at $KEY_PATH${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Key pair found: $KEY_PATH"
echo -e "${GREEN}✓${NC} Target EC2: $EC2_IP"
echo -e "${GREEN}✓${NC} User: $EC2_USER"
echo ""

# Step 1: Test SSH Connection
echo -e "${YELLOW}[Step 1/7]${NC} Testing SSH connection..."
if ssh -i "$KEY_PATH" -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$EC2_USER@$EC2_IP" "echo 'Connection successful'" 2>/dev/null; then
    echo -e "${GREEN}✓${NC} SSH connection successful"
else
    echo -e "${RED}✗${NC} Cannot connect to EC2 instance"
    echo -e "${YELLOW}Trying with ubuntu user...${NC}"
    EC2_USER="ubuntu"
    if ssh -i "$KEY_PATH" -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$EC2_USER@$EC2_IP" "echo 'Connection successful'" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} Connected with ubuntu user"
    else
        echo -e "${RED}✗${NC} Cannot connect. Please check:"
        echo "  - EC2 instance is running"
        echo "  - Security group allows SSH (port 22) from your IP"
        echo "  - IP address is correct"
        exit 1
    fi
fi
echo ""

# Step 2: Update system and install dependencies
echo -e "${YELLOW}[Step 2/7]${NC} Installing system dependencies..."
ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP" << 'ENDSSH'
set -e
echo "Updating system packages..."
sudo yum update -y 2>/dev/null || sudo apt-get update -y 2>/dev/null

echo "Installing Python 3 and pip..."
sudo yum install -y python3 python3-pip git 2>/dev/null || sudo apt-get install -y python3 python3-pip git 2>/dev/null

echo "Installing system dependencies for Python packages..."
sudo yum install -y gcc python3-devel 2>/dev/null || sudo apt-get install -y build-essential python3-dev 2>/dev/null

python3 --version
pip3 --version
ENDSSH
echo -e "${GREEN}✓${NC} System dependencies installed"
echo ""

# Step 3: Clone or update repository
echo -e "${YELLOW}[Step 3/7]${NC} Deploying application code..."
ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP" << ENDSSH
set -e
if [ -d "$PROJECT_DIR" ]; then
    echo "Updating existing repository..."
    cd $PROJECT_DIR
    git pull
else
    echo "Cloning repository..."
    git clone https://github.com/prakashkonangi543/vervium-cloudai.git $PROJECT_DIR
    cd $PROJECT_DIR
fi
ENDSSH
echo -e "${GREEN}✓${NC} Application code deployed"
echo ""

# Step 4: Install Python dependencies
echo -e "${YELLOW}[Step 4/7]${NC} Installing Python dependencies..."
ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP" << ENDSSH
set -e
cd $PROJECT_DIR
pip3 install --user -r requirements.txt
ENDSSH
echo -e "${GREEN}✓${NC} Python dependencies installed"
echo ""

# Step 5: Configure security group (instructions only)
echo -e "${YELLOW}[Step 5/7]${NC} Security group configuration..."
echo -e "${YELLOW}⚠${NC}  Please ensure your EC2 security group allows:"
echo "  - Port 22 (SSH) from your IP"
echo "  - Port 5000 (HTTP) from anywhere (0.0.0.0/0)"
echo ""
echo "To configure:"
echo "  1. Go to EC2 Console"
echo "  2. Select your instance"
echo "  3. Click Security tab → Security groups"
echo "  4. Edit inbound rules"
echo "  5. Add rule: Custom TCP, Port 5000, Source 0.0.0.0/0"
echo ""
read -p "Press Enter when security group is configured..."
echo ""

# Step 6: Stop any existing instance
echo -e "${YELLOW}[Step 6/7]${NC} Stopping any existing app instance..."
ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP" << 'ENDSSH'
pkill -f "python3.*app.py" 2>/dev/null || true
pkill -f "gunicorn.*app:app" 2>/dev/null || true
ENDSSH
echo -e "${GREEN}✓${NC} Cleaned up old instances"
echo ""

# Step 7: Start the application
echo -e "${YELLOW}[Step 7/7]${NC} Starting Vervium CloudAI application..."
ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP" << ENDSSH
set -e
cd $PROJECT_DIR
export PATH=\$HOME/.local/bin:\$PATH

# Start with Gunicorn (production)
nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
echo \$! > app.pid

sleep 3

if ps -p \$(cat app.pid) > /dev/null 2>&1; then
    echo "Application started successfully (PID: \$(cat app.pid))"
else
    echo "Failed to start application. Trying with Python directly..."
    nohup python3 app.py > app.log 2>&1 &
    echo \$! > app.pid
    sleep 3
    if ps -p \$(cat app.pid) > /dev/null 2>&1; then
        echo "Application started with Python (PID: \$(cat app.pid))"
    else
        echo "ERROR: Application failed to start"
        cat app.log
        exit 1
    fi
fi
ENDSSH
echo -e "${GREEN}✓${NC} Application started"
echo ""

# Test the deployment
echo -e "${YELLOW}Testing deployment...${NC}"
sleep 5

if curl -s -o /dev/null -w "%{http_code}" "http://$EC2_IP:5000/api/health" | grep -q "200"; then
    echo -e "${GREEN}✓${NC} Health check passed!"
    echo ""
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║                                                              ║${NC}"
    echo -e "${BLUE}║              🎉 DEPLOYMENT SUCCESSFUL! 🎉                   ║${NC}"
    echo -e "${BLUE}║                                                              ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${GREEN}Your Vervium CloudAI app is now live at:${NC}"
    echo ""
    echo -e "  ${BLUE}http://$EC2_IP:5000${NC}"
    echo ""
    echo -e "${GREEN}Test the API:${NC}"
    echo -e "  curl http://$EC2_IP:5000/api/health"
    echo ""
    echo -e "${GREEN}View logs:${NC}"
    echo -e "  ssh -i $KEY_PATH $EC2_USER@$EC2_IP 'tail -f ~/vervium-cloudai/app.log'"
    echo ""
    echo -e "${GREEN}Stop the app:${NC}"
    echo -e "  ssh -i $KEY_PATH $EC2_USER@$EC2_IP 'kill \$(cat ~/vervium-cloudai/app.pid)'"
    echo ""
else
    echo -e "${YELLOW}⚠${NC}  Health check failed. App may still be starting..."
    echo -e "Check logs with:"
    echo -e "  ssh -i $KEY_PATH $EC2_USER@$EC2_IP 'tail -100 ~/vervium-cloudai/app.log'"
fi
