#!/bin/bash

# Vervium CloudAI - Launch Instance from AMI
# This script launches a new EC2 instance from your AMI

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║      Vervium CloudAI - Launch Instance from AMI             ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Configuration
AMI_ID="$1"
INSTANCE_NAME="${2:-vervium-cloudai-instance-$(date +%s)}"
KEY_NAME="verviumcloudai"
KEY_PATH="$HOME/Downloads/verviumcloudai.pem"
SECURITY_GROUP="sg-0986783bd5bd06c4e"
INSTANCE_TYPE="t2.micro"
REGION="ap-southeast-2"

# Validate inputs
if [ -z "$AMI_ID" ]; then
    echo -e "${RED}Error: AMI ID required${NC}"
    echo ""
    echo "Usage: $0 <AMI_ID> [INSTANCE_NAME]"
    echo ""
    echo "Example:"
    echo "  $0 ami-0123456789abcdef0 my-instance"
    echo ""
    echo "To find your AMI ID:"
    echo "  aws ec2 describe-images --owners self --region $REGION"
    echo "  or check: ami-info.txt"
    exit 1
fi

if [ ! -f "$KEY_PATH" ]; then
    echo -e "${RED}Error: Key pair file not found at $KEY_PATH${NC}"
    exit 1
fi

# Check AWS CLI
if ! aws sts get-caller-identity &>/dev/null; then
    echo -e "${RED}✗ AWS CLI is not configured${NC}"
    echo "Please run: aws configure"
    exit 1
fi

echo -e "${GREEN}✓${NC} AWS CLI configured"
echo -e "${GREEN}✓${NC} Key pair found"
echo ""

# Verify AMI exists
echo -e "${YELLOW}[Step 1/5]${NC} Verifying AMI..."
AMI_STATE=$(aws ec2 describe-images \
    --image-ids $AMI_ID \
    --region $REGION \
    --query 'Images[0].State' \
    --output text 2>/dev/null)

if [ "$AMI_STATE" != "available" ]; then
    echo -e "${RED}✗ AMI not available or not found${NC}"
    echo "AMI State: $AMI_STATE"
    exit 1
fi

echo -e "${GREEN}✓${NC} AMI is available: $AMI_ID"

# Show AMI details
aws ec2 describe-images \
    --image-ids $AMI_ID \
    --region $REGION \
    --query 'Images[0].{Name:Name,Size:BlockDeviceMappings[0].Ebs.VolumeSize,Created:CreationDate}' \
    --output table

echo ""

# Confirm launch
echo -e "${YELLOW}Instance Configuration:${NC}"
echo "  Name:          $INSTANCE_NAME"
echo "  Type:          $INSTANCE_TYPE"
echo "  AMI:           $AMI_ID"
echo "  Key:           $KEY_NAME"
echo "  Security Group: $SECURITY_GROUP"
echo "  Region:        $REGION"
echo ""

read -p "Launch instance? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Launch instance
echo ""
echo -e "${YELLOW}[Step 2/5]${NC} Launching EC2 instance..."

INSTANCE_ID=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --instance-type $INSTANCE_TYPE \
    --key-name $KEY_NAME \
    --security-group-ids $SECURITY_GROUP \
    --region $REGION \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]" \
    --query 'Instances[0].InstanceId' \
    --output text)

if [ -z "$INSTANCE_ID" ]; then
    echo -e "${RED}✗ Failed to launch instance${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Instance launched: $INSTANCE_ID"
echo ""

# Wait for instance to be running
echo -e "${YELLOW}[Step 3/5]${NC} Waiting for instance to be running..."
echo "This can take 1-2 minutes..."
echo ""

aws ec2 wait instance-running \
    --instance-ids $INSTANCE_ID \
    --region $REGION

echo -e "${GREEN}✓${NC} Instance is running!"
echo ""

# Get instance details
echo -e "${YELLOW}[Step 4/5]${NC} Getting instance details..."
PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --region $REGION \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)

echo -e "${GREEN}✓${NC} Public IP: $PUBLIC_IP"
echo ""

# Display instance info
aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --region $REGION \
    --query 'Reservations[0].Instances[0].{ID:InstanceId,Name:Tags[?Key==`Name`].Value|[0],IP:PublicIpAddress,Type:InstanceType,State:State.Name}' \
    --output table

echo ""

# Wait for SSH to be ready
echo -e "${YELLOW}[Step 5/5]${NC} Waiting for SSH to be ready..."
sleep 30

# Test SSH connection
echo "Testing SSH connection..."
if ssh -i "$KEY_PATH" -o StrictHostKeyChecking=no -o ConnectTimeout=10 ubuntu@$PUBLIC_IP "echo 'SSH ready'" 2>/dev/null; then
    echo -e "${GREEN}✓${NC} SSH connection successful"
else
    echo -e "${YELLOW}⚠${NC} SSH not ready yet, please wait a moment and try manually"
fi

echo ""
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║               🎉 INSTANCE LAUNCHED! 🎉                       ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Save instance info
cat > "instance-$INSTANCE_ID.txt" << EOL
Instance Information
====================
Instance ID:   $INSTANCE_ID
Instance Name: $INSTANCE_NAME
Public IP:     $PUBLIC_IP
AMI ID:        $AMI_ID
Region:        $REGION
Launched:      $(date)

SSH Command:
ssh -i $KEY_PATH ubuntu@$PUBLIC_IP

Start App:
ssh -i $KEY_PATH ubuntu@$PUBLIC_IP << 'EOF'
cd ~/vervium-cloudai
source venv/bin/activate
nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
echo \$! > app.pid
echo "App started!"
EOF

App URL (after starting):
http://$PUBLIC_IP:5000

Console URL:
https://ap-southeast-2.console.aws.amazon.com/ec2/home?region=ap-southeast-2#Instances:instanceId=$INSTANCE_ID
EOL

echo -e "${GREEN}✓${NC} Instance information saved to: instance-$INSTANCE_ID.txt"
echo ""

echo -e "${YELLOW}Next Steps:${NC}"
echo ""
echo "1. SSH into the instance:"
echo "   ssh -i $KEY_PATH ubuntu@$PUBLIC_IP"
echo ""
echo "2. Start the Vervium CloudAI app:"
echo "   cd ~/vervium-cloudai"
echo "   source venv/bin/activate"
echo "   nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &"
echo "   echo \$! > app.pid"
echo ""
echo "3. Access the app:"
echo "   http://$PUBLIC_IP:5000"
echo ""
echo "Or use this one-liner to start the app:"
echo ""
echo "ssh -i $KEY_PATH ubuntu@$PUBLIC_IP << 'EOF'"
echo "cd ~/vervium-cloudai"
echo "source venv/bin/activate"
echo "nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &"
echo "echo \$! > app.pid"
echo "echo 'App started!'"
echo "EOF"
echo ""
echo -e "${GREEN}✓ Instance launch complete!${NC}"
