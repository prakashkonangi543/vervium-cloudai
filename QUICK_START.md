# Quick Start - Deploy to Render in 5 Minutes ⚡

## Prerequisites Check
- [ ] GitHub account
- [ ] Git installed
- [ ] Code in this directory

## 🚀 Fast Track Deployment

### 1. Push to GitHub (2 minutes)
```bash
# Commit your code
git commit -m "Initial commit: Vervium CloudAI"

# Create repo on GitHub: https://github.com/new
# Name it: vervium-cloudai

# Push
git remote add origin https://github.com/YOUR_USERNAME/vervium-cloudai.git
git branch -M main
git push -u origin main
```

### 2. Deploy on Render (3 minutes)

1. **Go to:** [https://render.com](https://render.com)
2. **Sign up** with GitHub
3. Click **"New +"** → **"Web Service"**
4. **Connect** your `vervium-cloudai` repository
5. **Configure:**
   - Name: `vervium-cloudai`
   - Runtime: Python 3
   - Build: `pip install -r requirements.txt`
   - Start: `gunicorn app:app`
   - Plan: Free (for testing) or Starter (for production)
6. Click **"Create Web Service"**

### 3. Test Your App

Visit: `https://vervium-cloudai.onrender.com` (use your actual app name)

```bash
# Or test with curl
curl https://your-app-name.onrender.com/api/health
```

## ✅ Done!

Your Vervium CloudAI app is now live on the internet! 🎉

---

## 🔄 Make Updates

```bash
# Edit your code
# Then:
git add .
git commit -m "Your changes"
git push origin main

# Render automatically deploys!
```

## 📖 Need More Help?

See the full [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for:
- Detailed explanations
- Troubleshooting
- Advanced configuration
- Custom domains
- Scaling options

## 🆘 Common Issues

**Free plan sleeping?**
- Upgrade to Starter ($7/mo) for always-on

**Build failed?**
- Check Render logs for errors
- Verify requirements.txt is correct

**Can't find your repo?**
- In Render, go to Account Settings → Configure GitHub

---

**Time to deployment: ~5 minutes** ⏱️
