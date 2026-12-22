#!/bin/bash

# Vervium CloudAI - Create AMI Script
# This script creates an AMI from your running EC2 instance

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║          Vervium CloudAI - Create AMI Script                 ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Configuration
INSTANCE_IP="32.236.225.110"
REGION="ap-southeast-2"
AMI_NAME="vervium-cloudai-v1.0-$(date +%Y%m%d)"
AMI_DESCRIPTION="Vervium CloudAI with Flask, Gunicorn, Python 3.14, and all dependencies"

# Check if AWS CLI is configured
if ! aws sts get-caller-identity &>/dev/null; then
    echo -e "${RED}✗ AWS CLI is not configured${NC}"
    echo ""
    echo "Please run: aws configure"
    echo ""
    echo "You'll need:"
    echo "  - AWS Access Key ID"
    echo "  - AWS Secret Access Key"
    echo "  - Default region: ap-southeast-2"
    echo ""
    exit 1
fi

echo -e "${GREEN}✓${NC} AWS CLI configured"

# Get instance ID
echo -e "${YELLOW}[Step 1/4]${NC} Finding your EC2 instance..."
INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=ip-address,Values=$INSTANCE_IP" \
    --region $REGION \
    --query 'Reservations[0].Instances[0].InstanceId' \
    --output text 2>/dev/null)

if [ "$INSTANCE_ID" == "None" ] || [ -z "$INSTANCE_ID" ]; then
    echo -e "${RED}✗ Could not find instance with IP $INSTANCE_IP${NC}"
    echo ""
    echo "Please check:"
    echo "  1. Instance is running"
    echo "  2. IP address is correct"
    echo "  3. You're in the right region"
    exit 1
fi

echo -e "${GREEN}✓${NC} Found instance: $INSTANCE_ID"
echo ""

# Get instance details
echo -e "${YELLOW}[Step 2/4]${NC} Getting instance details..."
aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --region $REGION \
    --query 'Reservations[0].Instances[0].{Name:Tags[?Key==`Name`].Value|[0],Type:InstanceType,State:State.Name}' \
    --output table

echo ""

# Confirm
echo -e "${YELLOW}AMI Configuration:${NC}"
echo "  Name:        $AMI_NAME"
echo "  Description: $AMI_DESCRIPTION"
echo "  Instance ID: $INSTANCE_ID"
echo "  Region:      $REGION"
echo ""

read -p "Create AMI? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Create AMI
echo ""
echo -e "${YELLOW}[Step 3/4]${NC} Creating AMI..."
echo "This will take 3-5 minutes..."
echo ""

AMI_ID=$(aws ec2 create-image \
    --instance-id $INSTANCE_ID \
    --name "$AMI_NAME" \
    --description "$AMI_DESCRIPTION" \
    --region $REGION \
    --tag-specifications "ResourceType=image,Tags=[{Key=Name,Value=$AMI_NAME},{Key=App,Value=VerviumCloudAI},{Key=Version,Value=1.0},{Key=CreatedDate,Value=$(date +%Y-%m-%d)}]" \
    --query 'ImageId' \
    --output text)

if [ -z "$AMI_ID" ]; then
    echo -e "${RED}✗ Failed to create AMI${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} AMI creation initiated: $AMI_ID"
echo ""

# Wait for AMI to be available
echo -e "${YELLOW}[Step 4/4]${NC} Waiting for AMI to be available..."
echo "This can take 3-5 minutes. Please wait..."
echo ""

aws ec2 wait image-available \
    --image-ids $AMI_ID \
    --region $REGION

echo -e "${GREEN}✓${NC} AMI is now available!"
echo ""

# Get AMI details
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║                  🎉 AMI CREATED! 🎉                          ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${GREEN}AMI Details:${NC}"
aws ec2 describe-images \
    --image-ids $AMI_ID \
    --region $REGION \
    --query 'Images[0].{Name:Name,ID:ImageId,State:State,Size:BlockDeviceMappings[0].Ebs.VolumeSize,Created:CreationDate}' \
    --output table

echo ""
echo -e "${GREEN}Your AMI ID: ${BLUE}$AMI_ID${NC}"
echo ""
echo "Save this information:"
cat > ami-info.txt << EOL
AMI Information
===============
AMI ID:       $AMI_ID
AMI Name:     $AMI_NAME
Region:       $REGION
Instance ID:  $INSTANCE_ID
Created:      $(date)
Description:  $AMI_DESCRIPTION

Launch Command:
aws ec2 run-instances \\
  --image-id $AMI_ID \\
  --instance-type t2.micro \\
  --key-name verviumcloudai \\
  --security-group-ids sg-0986783bd5bd06c4e \\
  --region $REGION \\
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=vervium-cloudai-instance-2}]'

Console URL:
https://ap-southeast-2.console.aws.amazon.com/ec2/home?region=ap-southeast-2#Images:visibility=owned-by-me;imageId=$AMI_ID
EOL

echo -e "${GREEN}✓${NC} AMI information saved to: ami-info.txt"
echo ""

echo -e "${YELLOW}Next Steps:${NC}"
echo "  1. Launch new instances from this AMI"
echo "  2. Use the launch-from-ami.sh script"
echo "  3. Or launch via AWS Console"
echo ""
echo "To launch 3 instances:"
echo "  ./launch-multiple-instances.sh $AMI_ID 3"
echo ""
echo -e "${GREEN}✓ AMI creation complete!${NC}"
