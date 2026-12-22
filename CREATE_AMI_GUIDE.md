# 🏗️ Create AMI from Vervium CloudAI EC2 Instance

## What is an AMI?

An **Amazon Machine Image (AMI)** is a template that contains:
- Operating system configuration
- Installed applications
- Application dependencies
- Custom configurations

With an AMI, you can:
- ✅ Launch multiple identical instances quickly
- ✅ Scale your application horizontally
- ✅ Deploy to different regions
- ✅ Create backups of your configured instance
- ✅ Share configurations across teams

---

## 📋 Your Current Instance

| Property | Value |
|----------|-------|
| **Instance Name** | vervium-cloud-ai |
| **Public IP** | 32.236.225.110 |
| **Region** | ap-southeast-2 (Sydney) |
| **Status** | Running with Vervium CloudAI app |

---

## 🎯 Method 1: Create AMI via AWS Console (Easiest) ⭐

### Step 1: Navigate to EC2 Console

1. Go to: https://ap-southeast-2.console.aws.amazon.com/ec2/

2. Click **"Instances"** in the left sidebar

3. Find your instance: **vervium-cloud-ai** (IP: 32.236.225.110)

### Step 2: Create the AMI

1. **Select your instance** (click the checkbox)

2. Click **"Actions"** dropdown (top right)

3. Select **"Image and templates"** → **"Create image"**

4. **Configure the AMI:**

   ```
   Image name:        vervium-cloudai-v1
   Image description: Vervium CloudAI with Flask, Gunicorn, and all dependencies
   
   No reboot:         ☐ Leave unchecked (recommended for consistency)
                      ☑ Check if you want zero downtime
   
   Instance volumes:  Keep defaults
   
   Tags (optional):
     Key: Name        Value: Vervium CloudAI AMI v1
     Key: App         Value: VerviumCloudAI
     Key: Version     Value: 1.0
   ```

5. Click **"Create image"**

### Step 3: Monitor AMI Creation

1. Click **"AMIs"** in the left sidebar (under "Images")

2. You'll see your AMI being created with status: **pending**

3. Wait 3-5 minutes for status to change to: **available**

4. **Copy the AMI ID** (looks like: `ami-0123456789abcdef0`)

---

## 🖥️ Method 2: Create AMI via AWS CLI

### Prerequisites

First, configure AWS CLI with your credentials:

```bash
aws configure
```

Enter:
- AWS Access Key ID
- AWS Secret Access Key
- Default region: `ap-southeast-2`
- Default output format: `json`

### Get Instance ID

```bash
# Find your instance ID
aws ec2 describe-instances \
  --filters "Name=ip-address,Values=32.236.225.110" \
  --region ap-southeast-2 \
  --query 'Reservations[0].Instances[0].InstanceId' \
  --output text
```

**Expected output:** `i-0123456789abcdef0`

### Create the AMI

```bash
# Replace INSTANCE_ID with your actual instance ID
aws ec2 create-image \
  --instance-id INSTANCE_ID \
  --name "vervium-cloudai-v1" \
  --description "Vervium CloudAI with Flask, Gunicorn, and all dependencies" \
  --region ap-southeast-2 \
  --tag-specifications 'ResourceType=image,Tags=[{Key=Name,Value=Vervium CloudAI AMI v1},{Key=App,Value=VerviumCloudAI},{Key=Version,Value=1.0}]'
```

**Expected output:**
```json
{
    "ImageId": "ami-0123456789abcdef0"
}
```

### Check AMI Status

```bash
# Replace AMI_ID with your AMI ID
aws ec2 describe-images \
  --image-ids AMI_ID \
  --region ap-southeast-2 \
  --query 'Images[0].{Name:Name,State:State,ImageId:ImageId}'
```

---

## ✅ What Gets Included in the AMI

Your AMI will contain:

### Operating System
- ✅ Ubuntu 26.04.1 LTS
- ✅ All system packages
- ✅ System configurations

### Application Stack
- ✅ Python 3.14
- ✅ Virtual environment (venv)
- ✅ Flask 3.0.0
- ✅ Gunicorn 21.2.0
- ✅ All Python dependencies

### Vervium CloudAI Application
- ✅ Application code (cloned from GitHub)
- ✅ Templates and static files
- ✅ Configuration files
- ✅ Logs and PID files

### Not Included
- ❌ Instance-specific data (IP address, instance ID)
- ❌ SSH key pairs (you'll specify these when launching)
- ❌ Security groups (you'll configure these)
- ❌ Running processes (app will need to be started)

---

## 🚀 Launch New Instances from Your AMI

### Via AWS Console

1. Go to **AMIs** (under Images)

2. Select your AMI: **vervium-cloudai-v1**

3. Click **"Launch instance from AMI"**

4. Configure:
   ```
   Name:              vervium-cloudai-instance-2
   Instance type:     t2.micro (or larger)
   Key pair:          Select verviumcloudai.pem
   Security group:    Select existing or create new
                      (must allow port 22 and 5000)
   Storage:           Keep defaults
   Number:            1 (or more for multiple instances)
   ```

5. Click **"Launch instance"**

6. **Start the app on new instance:**
   ```bash
   ssh -i ~/Downloads/verviumcloudai.pem ubuntu@NEW_IP_ADDRESS << 'EOF'
   cd ~/vervium-cloudai
   source venv/bin/activate
   nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
   echo $! > app.pid
   EOF
   ```

### Via AWS CLI

```bash
# Launch instance from AMI
aws ec2 run-instances \
  --image-id ami-YOUR_AMI_ID \
  --instance-type t2.micro \
  --key-name verviumcloudai \
  --security-group-ids sg-0986783bd5bd06c4e \
  --region ap-southeast-2 \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=vervium-cloudai-instance-2}]' \
  --count 1
```

---

## 🔄 Launch Multiple Instances at Once

### Create a Launch Script

Save this as `launch-multiple-instances.sh`:

```bash
#!/bin/bash

# Configuration
AMI_ID="ami-YOUR_AMI_ID"
KEY_NAME="verviumcloudai"
SECURITY_GROUP="sg-0986783bd5bd06c4e"
INSTANCE_TYPE="t2.micro"
REGION="ap-southeast-2"
COUNT=3  # Number of instances to launch

echo "🚀 Launching $COUNT instances from AMI: $AMI_ID"

# Launch instances
INSTANCE_IDS=$(aws ec2 run-instances \
  --image-id $AMI_ID \
  --instance-type $INSTANCE_TYPE \
  --key-name $KEY_NAME \
  --security-group-ids $SECURITY_GROUP \
  --region $REGION \
  --count $COUNT \
  --query 'Instances[*].InstanceId' \
  --output text)

echo "✅ Launched instances: $INSTANCE_IDS"

# Wait for instances to be running
echo "⏳ Waiting for instances to be running..."
aws ec2 wait instance-running \
  --instance-ids $INSTANCE_IDS \
  --region $REGION

echo "✅ All instances are running!"

# Get public IPs
echo ""
echo "📊 Instance Details:"
aws ec2 describe-instances \
  --instance-ids $INSTANCE_IDS \
  --region $REGION \
  --query 'Reservations[*].Instances[*].{ID:InstanceId,IP:PublicIpAddress,State:State.Name}' \
  --output table

echo ""
echo "🎉 Deployment complete!"
echo ""
echo "To start the app on each instance, run:"
echo "ssh -i ~/Downloads/verviumcloudai.pem ubuntu@IP_ADDRESS 'cd ~/vervium-cloudai && source venv/bin/activate && nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 & echo \$! > app.pid'"
```

Make it executable:
```bash
chmod +x launch-multiple-instances.sh
```

Run it:
```bash
./launch-multiple-instances.sh
```

---

## 🎯 Use Cases for Multiple Instances

### 1. High Availability
Launch instances in different availability zones:
```bash
# Instance in AZ A
aws ec2 run-instances --image-id ami-XXX --availability-zone ap-southeast-2a ...

# Instance in AZ B
aws ec2 run-instances --image-id ami-XXX --availability-zone ap-southeast-2b ...
```

### 2. Load Balancing
Create multiple instances behind an Application Load Balancer:
1. Launch 3+ instances from your AMI
2. Create an Application Load Balancer
3. Add instances to target group
4. Access via single URL

### 3. Blue-Green Deployment
- **Blue:** Current production (old version)
- **Green:** New version from updated AMI
- Switch traffic when ready

### 4. Disaster Recovery
- Keep AMI in multiple regions
- Launch quickly in case of regional failure

---

## 🔧 Automated Startup Script

To make the app start automatically when instance launches, create a user data script:

### Create User Data Script

Save as `user-data.sh`:

```bash
#!/bin/bash
# This script runs when the instance first launches

# Wait for system to be ready
sleep 30

# Start the application
cd /home/ubuntu/vervium-cloudai
source venv/bin/activate
nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
echo $! > app.pid

# Log startup
echo "$(date): Vervium CloudAI started automatically" >> /home/ubuntu/startup.log
```

### Use it when launching:

```bash
aws ec2 run-instances \
  --image-id ami-YOUR_AMI_ID \
  --instance-type t2.micro \
  --key-name verviumcloudai \
  --security-group-ids sg-0986783bd5bd06c4e \
  --region ap-southeast-2 \
  --user-data file://user-data.sh
```

Or via console: paste the script in **Advanced details** → **User data**

---

## 📊 AMI Management Best Practices

### Naming Convention
```
vervium-cloudai-v1.0-20241222
├─ App name
├─ Version
└─ Date
```

### Versioning Strategy
- **v1.0** - Initial release
- **v1.1** - Minor updates
- **v2.0** - Major changes

### Documentation
Create a file describing each AMI:

```yaml
AMI_ID: ami-0123456789abcdef0
Name: vervium-cloudai-v1.0-20241222
Date: 2024-12-22
Region: ap-southeast-2
Based_On: ubuntu/images/hvm-ssd/ubuntu-resolute-26.04-amd64-server
Installed:
  - Python 3.14
  - Flask 3.0.0
  - Gunicorn 21.2.0
  - Vervium CloudAI app
Changes:
  - Initial release
  - Basic Flask app with 3 endpoints
Notes:
  - App must be started manually or via user data
  - Port 5000 must be open in security group
```

### Cleanup Old AMIs
```bash
# List all your AMIs
aws ec2 describe-images --owners self --region ap-southeast-2

# Deregister old AMI (doesn't delete, just unregisters)
aws ec2 deregister-image --image-id ami-OLD_AMI_ID --region ap-southeast-2

# Delete associated snapshot
aws ec2 delete-snapshot --snapshot-id snap-SNAPSHOT_ID --region ap-southeast-2
```

---

## 💰 Cost Considerations

### AMI Storage Costs
- **EBS Snapshot:** ~$0.05 per GB-month
- **Your AMI:** ~8GB = ~$0.40/month

### Running Instances
- **t2.micro:** ~$8.50/month each
- **3 instances:** ~$25.50/month

### Data Transfer
- **Between AZs:** $0.01 per GB
- **To Internet:** First 1GB free, then $0.09 per GB

---

## ✅ Verification Checklist

After creating your AMI:

- [ ] AMI status is "available"
- [ ] AMI ID saved and documented
- [ ] Test launch: Launch one instance from AMI
- [ ] Test app: SSH in and start the app
- [ ] Test access: Visit http://NEW_IP:5000
- [ ] Test API: Curl health endpoint
- [ ] Security group: Configured correctly
- [ ] User data: Script created (optional)
- [ ] Documentation: AMI details recorded
- [ ] Tags: Properly labeled

---

## 🚨 Troubleshooting

### AMI Creation Fails
- **Issue:** "Failed to create image"
- **Solution:** Check if instance is in a good state, try again

### Can't Launch from AMI
- **Issue:** "AMI not found"
- **Solution:** Ensure you're in the correct region (ap-southeast-2)

### App Doesn't Start on New Instance
- **Issue:** App not running after launch
- **Solution:** 
  1. SSH into instance
  2. Check if app files exist: `ls ~/vervium-cloudai`
  3. Start manually: `cd ~/vervium-cloudai && source venv/bin/activate && gunicorn --bind 0.0.0.0:5000 app:app &`

### Wrong Python Version
- **Issue:** App fails due to Python version mismatch
- **Solution:** AMI captures exact environment, should work. Check logs: `tail -50 ~/vervium-cloudai/app.log`

---

## 📚 Next Steps After Creating AMI

1. **Test the AMI**
   - Launch a test instance
   - Verify everything works
   - Test app functionality

2. **Create Launch Template**
   - Standardize instance configuration
   - Include user data for auto-start
   - Version control your infrastructure

3. **Set Up Load Balancer**
   - Create Application Load Balancer
   - Add multiple instances
   - Enable health checks

4. **Implement Auto Scaling**
   - Create Auto Scaling Group
   - Define scaling policies
   - Set min/max instances

5. **Multi-Region Deployment**
   - Copy AMI to other regions
   - Launch instances globally
   - Reduce latency for users

---

## 🎓 What You'll Learn

By creating and using AMIs, you'll understand:

✅ **Infrastructure as Code** principles  
✅ **Immutable infrastructure** patterns  
✅ **Horizontal scaling** strategies  
✅ **Disaster recovery** planning  
✅ **Multi-region** deployments  
✅ **DevOps best practices**  

---

## 🔗 Resources

- [AWS AMI Documentation](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html)
- [Creating Amazon EBS-Backed AMIs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/creating-an-ami-ebs.html)
- [Sharing AMIs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/sharing-amis.html)
- [AMI Best Practices](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMI-best-practices.html)

---

**Start by creating your first AMI using the console method above!** 🚀
