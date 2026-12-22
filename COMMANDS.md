# 📝 Quick Command Reference

All the commands you need to deploy Vervium CloudAI to Render.

## 🏃‍♂️ Quick Deploy (Copy & Paste)

### Step 1: Push to GitHub

```bash
# Replace YOUR_USERNAME with your GitHub username
git remote add origin https://github.com/YOUR_USERNAME/vervium-cloudai.git
git push -u origin main
```

**Before running:** Create the repository on GitHub first at https://github.com/new

---

## 📋 All Commands by Section

### Git Setup (Already Done ✅)

```bash
# Initialize repository (already done)
git init

# Stage all files (already done)
git add .

# Initial commit (already done)
git commit -m "Initial commit: Vervium CloudAI application"
```

### Local Testing

```bash
# Create virtual environment
python3 -m venv venv

# Activate virtual environment
source venv/bin/activate  # On macOS/Linux
# or
venv\Scripts\activate     # On Windows

# Install dependencies
pip install -r requirements.txt

# Run the app
python app.py

# Test health endpoint
curl http://localhost:5000/api/health

# Test analyze endpoint
curl -X POST http://localhost:5000/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Testing locally!"}'

# Stop the app
# Press Ctrl+C in the terminal where app is running
```

### GitHub Push

```bash
# Add remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/vervium-cloudai.git

# Push to GitHub
git push -u origin main

# Verify remote
git remote -v
```

### After Making Changes

```bash
# Check what changed
git status

# Stage changes
git add .

# Commit with message
git commit -m "Describe your changes here"

# Push to GitHub (triggers auto-deploy on Render)
git push origin main
```

### Generate Secret Key

```bash
# Generate a secure SECRET_KEY for Render
python -c "import secrets; print(secrets.token_hex(32))"
```

Copy the output and add it as `SECRET_KEY` environment variable in Render.

---

## 🧪 Testing After Deployment

Replace `YOUR-APP-NAME` with your actual Render app name.

### Test Health Endpoint

```bash
curl https://YOUR-APP-NAME.onrender.com/api/health
```

**Expected response:**
```json
{
  "status": "healthy",
  "timestamp": "2024-12-22T...",
  "service": "Vervium CloudAI"
}
```

### Test Text Analysis

```bash
curl -X POST https://YOUR-APP-NAME.onrender.com/api/analyze \
  -H "Content-Type: application/json" \
  -d '{"text":"Testing Vervium CloudAI on Render!"}'
```

**Expected response:**
```json
{
  "text": "Testing Vervium CloudAI on Render!",
  "length": 36,
  "word_count": 6,
  "sentiment": "neutral",
  "processed_at": "2024-12-22T..."
}
```

### Test Prediction Endpoint

```bash
curl -X POST https://YOUR-APP-NAME.onrender.com/api/predict \
  -H "Content-Type: application/json" \
  -d '{"input":"sample input data"}'
```

### Open in Browser

```bash
# macOS
open https://YOUR-APP-NAME.onrender.com

# Linux
xdg-open https://YOUR-APP-NAME.onrender.com

# Windows
start https://YOUR-APP-NAME.onrender.com
```

---

## 🔧 Troubleshooting Commands

### View Local Logs

```bash
# If you started app in background
cat app.log
```

### Check Python Version

```bash
python --version
# Should be 3.7 or higher
```

### Verify Dependencies

```bash
pip list
# Should show Flask, gunicorn, Werkzeug
```

### Check File Structure

```bash
# List all files
ls -la

# Check specific files exist
ls Procfile runtime.txt requirements.txt app.py
```

### Git Troubleshooting

```bash
# Check current branch
git branch

# Check remote
git remote -v

# View commit history
git log --oneline

# See what files are tracked
git ls-files
```

---

## 🎯 Development Workflow

### Complete Development Cycle

```bash
# 1. Make changes to your code
# Edit app.py, templates/index.html, etc.

# 2. Test locally
python app.py
# Test in browser: http://localhost:5000

# 3. Commit changes
git add .
git commit -m "Add new feature"

# 4. Push to GitHub
git push origin main

# 5. Render automatically deploys
# Wait 2-5 minutes, then test live app

# 6. Verify deployment
curl https://YOUR-APP-NAME.onrender.com/api/health
```

---

## 📦 Package Management

### Update Dependencies

```bash
# Update a package
pip install --upgrade flask

# Freeze updated dependencies
pip freeze > requirements.txt

# Commit and push
git add requirements.txt
git commit -m "Update Flask version"
git push origin main
```

### Add New Package

```bash
# Install new package
pip install package-name

# Add to requirements
pip freeze > requirements.txt

# Commit and push
git add requirements.txt
git commit -m "Add package-name"
git push origin main
```

---

## 🌐 Multiple Environments

### Environment Variables Locally

```bash
# Create .env file (not committed to Git)
echo "SECRET_KEY=your-local-secret" > .env

# Install python-dotenv
pip install python-dotenv

# Load in app.py:
# from dotenv import load_dotenv
# load_dotenv()
```

---

## 🔍 Debugging Commands

### Check if Port is in Use

```bash
# macOS/Linux
lsof -i :5000

# Kill process on port 5000
kill -9 $(lsof -t -i:5000)
```

### Test DNS Resolution

```bash
nslookup YOUR-APP-NAME.onrender.com
```

### Check SSL Certificate

```bash
curl -vI https://YOUR-APP-NAME.onrender.com
```

---

## 📊 Monitoring Commands

### Watch Logs in Real-Time (Render CLI)

```bash
# Install Render CLI (macOS)
brew tap render-oss/render
brew install render

# Login
render login

# View logs
render logs
```

### Monitor Response Times

```bash
# Simple response time test
time curl https://YOUR-APP-NAME.onrender.com/api/health

# Continuous monitoring (every 10 seconds)
while true; do
  echo "$(date): $(curl -s -o /dev/null -w '%{time_total}' https://YOUR-APP-NAME.onrender.com/api/health)s"
  sleep 10
done
```

---

## 🚀 Useful Aliases (Optional)

Add these to your `~/.bashrc` or `~/.zshrc`:

```bash
# Quick aliases for development
alias venv-activate='source venv/bin/activate'
alias run-app='python app.py'
alias git-quick='git add . && git commit -m "Quick update" && git push'
alias test-health='curl http://localhost:5000/api/health'

# After adding, reload shell:
source ~/.bashrc  # or ~/.zshrc
```

---

## 📝 Notes

- Replace `YOUR_USERNAME` with your actual GitHub username
- Replace `YOUR-APP-NAME` with your actual Render app name
- All `git` commands assume you're in the project directory
- Activate virtual environment before running Python commands
- Some commands may need `sudo` on Linux systems

---

## 🔗 Quick Links

| Resource | URL |
|----------|-----|
| Create GitHub Repo | https://github.com/new |
| Render Dashboard | https://dashboard.render.com |
| Render Sign Up | https://render.com |
| Generate SSH Key | https://docs.github.com/en/authentication/connecting-to-github-with-ssh |

---

## 💾 Save This File

Bookmark this page or keep this file handy for quick reference during development!

**Most Common Command:**
```bash
git add . && git commit -m "Your message" && git push origin main
```

This commits and pushes your changes, triggering automatic deployment on Render! 🚀
