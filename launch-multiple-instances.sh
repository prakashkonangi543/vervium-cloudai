#!/bin/bash

# Vervium CloudAI - Launch Multiple Instances from AMI
# This script launches multiple EC2 instances for scaling/load balancing

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║    Vervium CloudAI - Launch Multiple Instances from AMI     ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Configuration
AMI_ID="$1"
COUNT="${2:-3}"
KEY_NAME="verviumcloudai"
KEY_PATH="$HOME/Downloads/verviumcloudai.pem"
SECURITY_GROUP="sg-0986783bd5bd06c4e"
INSTANCE_TYPE="t2.micro"
REGION="ap-southeast-2"

# Validate inputs
if [ -z "$AMI_ID" ]; then
    echo -e "${RED}Error: AMI ID required${NC}"
    echo ""
    echo "Usage: $0 <AMI_ID> [COUNT]"
    echo ""
    echo "Example:"
    echo "  $0 ami-0123456789abcdef0 3"
    echo ""
    echo "This will launch 3 instances from the specified AMI"
    exit 1
fi

if ! [[ "$COUNT" =~ ^[0-9]+$ ]] || [ "$COUNT" -lt 1 ] || [ "$COUNT" -gt 10 ]; then
    echo -e "${RED}Error: COUNT must be between 1 and 10${NC}"
    exit 1
fi

# Check prerequisites
if ! aws sts get-caller-identity &>/dev/null; then
    echo -e "${RED}✗ AWS CLI is not configured${NC}"
    exit 1
fi

if [ ! -f "$KEY_PATH" ]; then
    echo -e "${RED}✗ Key pair file not found at $KEY_PATH${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} AWS CLI configured"
echo -e "${GREEN}✓${NC} Key pair found"
echo ""

# Verify AMI
echo -e "${YELLOW}[Step 1/6]${NC} Verifying AMI..."
AMI_NAME=$(aws ec2 describe-images \
    --image-ids $AMI_ID \
    --region $REGION \
    --query 'Images[0].Name' \
    --output text 2>/dev/null)

if [ "$AMI_NAME" == "None" ] || [ -z "$AMI_NAME" ]; then
    echo -e "${RED}✗ AMI not found or not accessible${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} AMI verified: $AMI_NAME"
echo ""

# Confirm launch
echo -e "${YELLOW}Launch Configuration:${NC}"
echo "  AMI ID:        $AMI_ID"
echo "  AMI Name:      $AMI_NAME"
echo "  Instance Type: $INSTANCE_TYPE"
echo "  Count:         $COUNT instances"
echo "  Region:        $REGION"
echo "  Security Group: $SECURITY_GROUP"
echo ""
echo -e "${YELLOW}⚠ This will launch $COUNT EC2 instances${NC}"
echo ""

read -p "Continue? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

# Launch instances
echo ""
echo -e "${YELLOW}[Step 2/6]${NC} Launching $COUNT instances..."

INSTANCE_IDS=$(aws ec2 run-instances \
    --image-id $AMI_ID \
    --instance-type $INSTANCE_TYPE \
    --key-name $KEY_NAME \
    --security-group-ids $SECURITY_GROUP \
    --region $REGION \
    --count $COUNT \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=vervium-cloudai-$(date +%Y%m%d)},{Key=App,Value=VerviumCloudAI},{Key=LaunchedFrom,Value=AMI-$AMI_ID}]" \
    --query 'Instances[*].InstanceId' \
    --output text)

if [ -z "$INSTANCE_IDS" ]; then
    echo -e "${RED}✗ Failed to launch instances${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Launched instances: $INSTANCE_IDS"
echo ""

# Convert to array
IFS=' ' read -r -a INSTANCE_ARRAY <<< "$INSTANCE_IDS"

# Tag instances with numbers
echo -e "${YELLOW}[Step 3/6]${NC} Tagging instances..."
COUNTER=1
for INSTANCE_ID in "${INSTANCE_ARRAY[@]}"; do
    aws ec2 create-tags \
        --resources $INSTANCE_ID \
        --tags "Key=Name,Value=vervium-cloudai-instance-$COUNTER" \
        --region $REGION
    echo -e "${GREEN}✓${NC} Tagged $INSTANCE_ID as vervium-cloudai-instance-$COUNTER"
    ((COUNTER++))
done
echo ""

# Wait for instances to be running
echo -e "${YELLOW}[Step 4/6]${NC} Waiting for instances to be running..."
echo "This can take 1-2 minutes..."
echo ""

aws ec2 wait instance-running \
    --instance-ids $INSTANCE_IDS \
    --region $REGION

echo -e "${GREEN}✓${NC} All instances are running!"
echo ""

# Get instance details
echo -e "${YELLOW}[Step 5/6]${NC} Getting instance details..."
aws ec2 describe-instances \
    --instance-ids $INSTANCE_IDS \
    --region $REGION \
    --query 'Reservations[*].Instances[*].{ID:InstanceId,Name:Tags[?Key==`Name`].Value|[0],IP:PublicIpAddress,State:State.Name}' \
    --output table

echo ""

# Save instance information
DEPLOYMENT_FILE="deployment-$(date +%Y%m%d-%H%M%S).txt"
cat > "$DEPLOYMENT_FILE" << EOL
Vervium CloudAI - Multi-Instance Deployment
============================================
Deployment Date: $(date)
AMI ID:          $AMI_ID
AMI Name:        $AMI_NAME
Region:          $REGION
Instance Count:  $COUNT
Instance Type:   $INSTANCE_TYPE

Instance Details:
=================
EOL

# Get each instance's details
COUNTER=1
for INSTANCE_ID in "${INSTANCE_ARRAY[@]}"; do
    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids $INSTANCE_ID \
        --region $REGION \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text)
    
    cat >> "$DEPLOYMENT_FILE" << EOL

Instance $COUNTER:
  ID:  $INSTANCE_ID
  IP:  $PUBLIC_IP
  SSH: ssh -i $KEY_PATH ubuntu@$PUBLIC_IP
  URL: http://$PUBLIC_IP:5000
EOL
    ((COUNTER++))
done

cat >> "$DEPLOYMENT_FILE" << EOL


Start App on All Instances:
============================
EOL

for INSTANCE_ID in "${INSTANCE_ARRAY[@]}"; do
    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids $INSTANCE_ID \
        --region $REGION \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text)
    
    cat >> "$DEPLOYMENT_FILE" << EOL

ssh -i $KEY_PATH ubuntu@$PUBLIC_IP << 'EOF'
cd ~/vervium-cloudai
source venv/bin/activate
nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
echo \$! > app.pid
echo "App started on \$(hostname)"
EOF
EOL
done

echo -e "${GREEN}✓${NC} Deployment information saved to: $DEPLOYMENT_FILE"
echo ""

# Wait for SSH
echo -e "${YELLOW}[Step 6/6]${NC} Waiting for SSH to be ready (30 seconds)..."
sleep 30
echo ""

# Display summary
echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}║          🎉 MULTI-INSTANCE DEPLOYMENT COMPLETE! 🎉           ║${NC}"
echo -e "${BLUE}║                                                              ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${GREEN}Successfully launched $COUNT instances!${NC}"
echo ""

echo -e "${YELLOW}Instance URLs:${NC}"
for INSTANCE_ID in "${INSTANCE_ARRAY[@]}"; do
    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids $INSTANCE_ID \
        --region $REGION \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text)
    echo "  • http://$PUBLIC_IP:5000"
done

echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo ""
echo "1. Start the app on all instances:"
echo "   ./start-all-apps.sh"
echo ""
echo "2. Or manually start on each instance:"
echo "   See: $DEPLOYMENT_FILE"
echo ""
echo "3. Set up a load balancer (optional):"
echo "   - Create Application Load Balancer in AWS Console"
echo "   - Add all instances to target group"
echo "   - Access via single URL"
echo ""

# Create start-all script
cat > start-all-apps.sh << 'STARTSCRIPT'
#!/bin/bash
# Start Vervium CloudAI on all instances

INSTANCES=(
STARTSCRIPT

for INSTANCE_ID in "${INSTANCE_ARRAY[@]}"; do
    PUBLIC_IP=$(aws ec2 describe-instances \
        --instance-ids $INSTANCE_ID \
        --region $REGION \
        --query 'Reservations[0].Instances[0].PublicIpAddress' \
        --output text)
    echo "    \"$PUBLIC_IP\"" >> start-all-apps.sh
done

cat >> start-all-apps.sh << 'STARTSCRIPT'
)

KEY_PATH="$HOME/Downloads/verviumcloudai.pem"

echo "Starting Vervium CloudAI on all instances..."
echo ""

for IP in "${INSTANCES[@]}"; do
    echo "Starting on $IP..."
    ssh -i "$KEY_PATH" -o StrictHostKeyChecking=no ubuntu@$IP << 'EOF'
cd ~/vervium-cloudai
source venv/bin/activate
pkill -f gunicorn 2>/dev/null || true
nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
echo $! > app.pid
echo "✓ App started (PID: $(cat app.pid))"
EOF
    echo "✓ Started on $IP"
    echo ""
done

echo "✓ All instances started!"
echo ""
echo "Test the instances:"
for IP in "${INSTANCES[@]}"; do
    echo "  curl http://$IP:5000/api/health"
done
STARTSCRIPT

chmod +x start-all-apps.sh

echo -e "${GREEN}✓${NC} Created start-all-apps.sh script"
echo ""

echo -e "${YELLOW}📊 Deployment Summary:${NC}"
echo "  Instances:     $COUNT"
echo "  Details:       $DEPLOYMENT_FILE"
echo "  Start Script:  ./start-all-apps.sh"
echo ""

echo -e "${GREEN}✓ Multi-instance deployment complete!${NC}"
