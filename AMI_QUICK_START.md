# ⚡ AMI Quick Start - Create & Deploy

Fast track guide to create an AMI and deploy multiple instances.

---

## 🎯 What You'll Do

1. Create an AMI from your running instance
2. Launch new instances from the AMI
3. Deploy Vervium CloudAI on multiple VMs

**Total Time:** 10-15 minutes

---

## 📋 Prerequisites

- ✅ EC2 instance running (vervium-cloud-ai at 32.236.225.110)
- ✅ AWS CLI configured with credentials
- ✅ SSH key (verviumcloudai.pem) in ~/Downloads/

---

## 🚀 Option 1: AWS Console (Easiest)

### Create AMI (5 minutes)

1. **Go to EC2 Console:**  
   https://ap-southeast-2.console.aws.amazon.com/ec2/

2. **Select your instance** (vervium-cloud-ai)

3. **Actions** → **Image and templates** → **Create image**

4. **Configure:**
   ```
   Name: vervium-cloudai-v1
   Description: Vervium CloudAI production image
   No reboot: ☐ (unchecked)
   ```

5. **Create image** → Wait 3-5 minutes

6. **Copy the AMI ID** (ami-xxxxx)

### Launch New Instance (3 minutes)

1. **Go to AMIs** (left sidebar under Images)

2. **Select your AMI** → **Launch instance from AMI**

3. **Configure:**
   ```
   Name: vervium-cloudai-instance-2
   Instance type: t2.micro
   Key pair: verviumcloudai
   Security group: Select existing (sg-0986783bd5bd06c4e)
   ```

4. **Launch instance**

5. **Wait 2 minutes** for instance to run

6. **Get Public IP** from instance details

### Start the App (1 minute)

```bash
# Replace NEW_IP with your new instance IP
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@NEW_IP << 'EOF'
cd ~/vervium-cloudai
source venv/bin/activate
nohup gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 &
echo $! > app.pid
echo "✓ App started!"
EOF
```

7. **Test:** `curl http://NEW_IP:5000/api/health`

---

## 🖥️ Option 2: Command Line (Automated)

### Setup AWS CLI

```bash
# Configure if not done already
aws configure
```

Enter your:
- AWS Access Key ID
- AWS Secret Access Key  
- Region: `ap-southeast-2`

### Create AMI

```bash
cd /Users/prakash/learning/tutorial
./create-ami.sh
```

This will:
- Find your running instance
- Create an AMI
- Wait for it to be available
- Save AMI ID to `ami-info.txt`

**Time:** ~5 minutes

### Launch Single Instance

```bash
# Get AMI ID from ami-info.txt
AMI_ID=$(grep "AMI ID:" ami-info.txt | awk '{print $3}')

# Launch instance
./launch-from-ami.sh $AMI_ID my-instance-name
```

This will:
- Launch a new EC2 instance
- Wait for it to be ready
- Save details to `instance-*.txt`

**Time:** ~3 minutes

### Launch Multiple Instances

```bash
# Launch 3 instances
./launch-multiple-instances.sh $AMI_ID 3
```

This will:
- Launch 3 instances simultaneously
- Tag them appropriately
- Save all details to `deployment-*.txt`
- Create `start-all-apps.sh` script

**Time:** ~5 minutes

### Start Apps on All Instances

```bash
./start-all-apps.sh
```

This will:
- SSH into each instance
- Start Gunicorn
- Verify app is running

**Time:** ~1 minute

---

## ✅ Verification

### Check Single Instance

```bash
# Replace IP with your instance IP
curl http://IP:5000/api/health

# Should return:
# {"service":"Vervium CloudAI","status":"healthy","timestamp":"..."}
```

### Check All Instances

```bash
# If you deployed multiple instances
for ip in IP1 IP2 IP3; do
    echo "Testing $ip..."
    curl -s http://$ip:5000/api/health | jq .status
done
```

---

## 📊 What You Get

After creating the AMI, you can:

✅ Launch unlimited instances quickly  
✅ Scale horizontally for high traffic  
✅ Deploy to multiple regions  
✅ Create backups for disaster recovery  
✅ Share configurations with team  

---

## 🎯 Real-World Scenarios

### Scenario 1: High Availability

Deploy in 3 availability zones:

```bash
# Launch in different AZs
aws ec2 run-instances --image-id ami-XXX --availability-zone ap-southeast-2a ...
aws ec2 run-instances --image-id ami-XXX --availability-zone ap-southeast-2b ...
aws ec2 run-instances --image-id ami-XXX --availability-zone ap-southeast-2c ...
```

### Scenario 2: Load Balancing

1. Create AMI
2. Launch 3+ instances
3. Create Application Load Balancer
4. Add instances to target group
5. Access via single URL

### Scenario 3: Blue-Green Deployment

1. **Blue:** Current instances (v1.0)
2. **Green:** New instances from updated AMI (v1.1)
3. Test green environment
4. Switch traffic when ready

### Scenario 4: Auto Scaling

1. Create AMI
2. Create Launch Template
3. Create Auto Scaling Group
4. Set min/max/desired capacity
5. Auto scale based on CPU/traffic

---

## 💡 Pro Tips

1. **Naming Convention**
   ```
   vervium-cloudai-v1.0-20241222
   ├─ App name
   ├─ Version
   └─ Date
   ```

2. **Tag Everything**
   ```
   Name: Vervium CloudAI AMI
   App: VerviumCloudAI
   Version: 1.0
   Environment: Production
   ```

3. **Document Each AMI**
   - What changed
   - Date created
   - Based on which instance
   - Special configurations

4. **Test Before Scaling**
   - Launch one instance
   - Verify everything works
   - Then launch multiple

5. **Automate Startup**
   - Add user data script
   - App starts automatically
   - No manual SSH needed

---

## 🔧 Troubleshooting

### AMI Creation Stuck
- **Wait:** Can take 5-10 minutes
- **Check:** EC2 Console → AMIs for status

### Can't Launch Instance
- **Region:** Ensure you're in ap-southeast-2
- **AMI State:** Must be "available"
- **Permissions:** Check IAM permissions

### App Not Starting
- **SSH in:** Check if files exist
- **Logs:** `tail -50 ~/vervium-cloudai/app.log`
- **Manual start:** Run gunicorn command manually

### Wrong Python Version
- AMI captures exact environment
- Should match original instance
- Check: `python3 --version`

---

## 📚 Commands Cheat Sheet

```bash
# Create AMI
./create-ami.sh

# Launch single instance
./launch-from-ami.sh AMI_ID instance-name

# Launch multiple (3 instances)
./launch-multiple-instances.sh AMI_ID 3

# Start apps on all
./start-all-apps.sh

# List your AMIs
aws ec2 describe-images --owners self --region ap-southeast-2

# List running instances
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --region ap-southeast-2 \
  --query 'Reservations[*].Instances[*].{ID:InstanceId,IP:PublicIpAddress,Name:Tags[?Key==`Name`].Value|[0]}'

# Terminate instance
aws ec2 terminate-instances --instance-ids i-XXX --region ap-southeast-2

# Delete AMI
aws ec2 deregister-image --image-id ami-XXX --region ap-southeast-2
```

---

## 💰 Cost Calculator

| Resource | Quantity | Cost/Month |
|----------|----------|------------|
| AMI Storage (8GB) | 1 | $0.40 |
| t2.micro instances | 3 | $25.50 |
| Data transfer | ~10GB | $0.90 |
| **Total** | | **~$27/month** |

*Free tier: 750 hours/month t2.micro (first 12 months)*

---

## 🎓 What You Learned

By completing this, you now know:

✅ How to create custom AMIs  
✅ Launch instances from AMIs  
✅ Deploy applications at scale  
✅ Automate instance provisioning  
✅ Manage multiple VMs  
✅ Horizontal scaling concepts  

---

## 🚀 Next Steps

1. ✅ Create your first AMI
2. ✅ Launch a test instance
3. ✅ Verify app works
4. ✅ Launch multiple instances
5. ⬜ Set up load balancer
6. ⬜ Implement auto-scaling
7. ⬜ Deploy to multiple regions

---

## 📖 Full Documentation

For detailed guides, see:
- **CREATE_AMI_GUIDE.md** - Comprehensive AMI guide
- **AWS_DEPLOYMENT_SUCCESS.md** - AWS deployment details
- **CONFIGURE_SECURITY_GROUP.md** - Security setup

---

**Start creating your AMI now!** 🏗️

Choose:
- **Console:** Follow "Option 1" above
- **CLI:** Run `./create-ami.sh`

---

<div align="center">

**Time to Scale:** ~10-15 minutes total  
**Result:** Multiple VMs running your app  
**Skill:** DevOps infrastructure automation  

🎯 **Let's build that AMI!**

</div>
