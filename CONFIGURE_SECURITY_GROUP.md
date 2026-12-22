# Configure AWS Security Group for Vervium CloudAI

## 🔒 Security Group Configuration

Your app is running on EC2, but we need to open port 5000 to access it from the internet.

### Quick Info:
- **Instance:** vervium-cloud-ai
- **Public IP:** 32.236.225.110
- **Security Group:** sg-0986783bd5bd06c4e (launch-wizard-2)
- **Port Needed:** 5000 (HTTP)

---

## 📋 Step-by-Step Instructions

### Option 1: Via AWS Console (Easiest) ⭐

1. **Go to EC2 Console:**
   - Open: https://ap-southeast-2.console.aws.amazon.com/ec2/
   
2. **Navigate to Security Groups:**
   - Click **"Security Groups"** in the left sidebar (under "Network & Security")
   - OR click on your instance → Click the **"Security"** tab → Click your security group name

3. **Find Your Security Group:**
   - Look for: **launch-wizard-2** (sg-0986783bd5bd06c4e)
   - Click on it

4. **Edit Inbound Rules:**
   - Click the **"Inbound rules"** tab
   - Click **"Edit inbound rules"** button

5. **Add New Rule:**
   - Click **"Add rule"**
   - Configure the new rule:
     ```
     Type:        Custom TCP
     Protocol:    TCP
     Port range:  5000
     Source:      0.0.0.0/0
     Description: Vervium CloudAI web app
     ```

6. **Save:**
   - Click **"Save rules"**

7. **Verify:**
   - You should now see the rule in your inbound rules list

---

## 🧪 Test Your App

After configuring the security group, test these endpoints:

### Health Check
```bash
curl http://32.236.225.110:5000/api/health
```

**Expected output:**
```json
{
  "status": "healthy",
  "timestamp": "2024-12-22T...",
  "service": "Vervium CloudAI"
}
```

### Open in Browser
```bash
open http://32.236.225.110:5000
```

Or visit: **http://32.236.225.110:5000**

You should see the beautiful Vervium CloudAI interface!

### Test Text Analysis
```bash
curl -X POST http://32.236.225.110:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Testing Vervium CloudAI on AWS EC2!"}'
```

---

## 📊 Current Security Group Rules

After adding the rule, your security group should have:

| Type | Protocol | Port | Source | Description |
|------|----------|------|--------|-------------|
| SSH | TCP | 22 | Your IP | SSH access |
| Custom TCP | TCP | 5000 | 0.0.0.0/0 | Vervium CloudAI |

---

## ⚠️ Security Note

**Port 5000 is now open to the internet (0.0.0.0/0)**

For production, you should:
1. Use a proper domain name
2. Add SSL/TLS (HTTPS)
3. Use port 80 or 443
4. Add authentication
5. Use AWS Application Load Balancer
6. Restrict access by IP if needed

For this tutorial/demo, opening port 5000 is fine!

---

## 🔧 Troubleshooting

### Can't access the app?

**Check 1: Security group rule added?**
```bash
aws ec2 describe-security-groups --group-ids sg-0986783bd5bd06c4e --region ap-southeast-2
```

**Check 2: App is running?**
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'ps aux | grep gunicorn'
```

**Check 3: View app logs**
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'tail -50 ~/vervium-cloudai/app.log'
```

**Check 4: Test locally on EC2**
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'curl http://localhost:5000/api/health'
```

---

## 🛠️ Manage Your App

### View Logs
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'tail -f ~/vervium-cloudai/app.log'
```

### Stop App
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'kill $(cat ~/vervium-cloudai/app.pid)'
```

### Start App
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'cd ~/vervium-cloudai && nohup venv/bin/gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 & echo $! > app.pid'
```

### Restart App
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'kill $(cat ~/vervium-cloudai/app.pid) && cd ~/vervium-cloudai && nohup venv/bin/gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 & echo $! > app.pid'
```

### Update App (after git push)
```bash
ssh -i ~/Downloads/verviumcloudai.pem ubuntu@32.236.225.110 'cd ~/vervium-cloudai && git pull && kill $(cat app.pid) && nohup venv/bin/gunicorn --bind 0.0.0.0:5000 app:app > app.log 2>&1 & echo $! > app.pid'
```

---

## ✅ Success Checklist

- [ ] Security group rule added for port 5000
- [ ] App responds to health check: `curl http://32.236.225.110:5000/api/health`
- [ ] Web interface loads in browser: http://32.236.225.110:5000
- [ ] Text analysis works in the UI
- [ ] Can view logs via SSH

---

## 🎉 Once Working

Your Vervium CloudAI app will be:

✅ Running on AWS EC2  
✅ Accessible from anywhere at http://32.236.225.110:5000  
✅ Using Gunicorn production server  
✅ Serving the beautiful gradient UI  
✅ Processing API requests  

---

**Configure the security group now and test your app!** 🚀
