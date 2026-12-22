# Vervium CloudAI Application

A cloud-native AI application built with Flask, deployable on multiple platforms: Render (PaaS), AWS EC2, Docker, and Kubernetes.

## Features

- 🤖 AI-powered text analysis
- ☁️ Cloud-native architecture
- ⚡ Fast and scalable
- 🔒 Secure API endpoints
- 📊 Health monitoring

## Tech Stack

- **Backend**: Flask (Python)
- **Web Server**: Gunicorn
- **Platforms**: Render (PaaS), AWS EC2, Docker, Kubernetes
- **Frontend**: HTML5, CSS3, Vanilla JavaScript
- **Container**: Docker with multi-stage builds
- **Orchestration**: Kubernetes with auto-scaling

## Local Development

### Prerequisites

- Python 3.11+
- pip

### Setup

1. Clone the repository or navigate to the project directory

2. Create a virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

4. Run the application:
```bash
python app.py
```

5. Open your browser and navigate to:
```
http://localhost:5000
```

## Deployment Options

### 🐳 Docker (Port 8080)

Build and run with Docker:

```bash
# Build image
docker build -t vervium-cloudai:latest .

# Run container
docker run -d --name vervium-cloudai -p 8080:8080 vervium-cloudai:latest

# Test
curl http://localhost:8080/api/health
```

**Documentation**: [DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md), [DOCKER_QUICK_START.md](DOCKER_QUICK_START.md)

### ☸️ Kubernetes (Local Cluster)

Deploy to local Kubernetes (Docker Desktop or Minikube):

```bash
# Automated deployment
./deploy-k8s.sh

# Or manual
kubectl apply -f k8s/
kubectl wait --for=condition=available --timeout=300s deployment/vervium-cloudai

# Access (Docker Desktop)
curl http://localhost:30080/api/health

# Access (Minikube)
minikube service vervium-cloudai-service
```

**Documentation**: [KUBERNETES_README.md](KUBERNETES_README.md), [KUBERNETES_QUICK_START.md](KUBERNETES_QUICK_START.md), [KUBERNETES_SETUP.md](KUBERNETES_SETUP.md)

### ☁️ AWS EC2

**Live Deployment**: http://32.236.225.110:5000

Deploy to AWS EC2 instance:

```bash
./deploy-to-ec2.sh
```

**Documentation**: [AWS_DEPLOYMENT_SUCCESS.md](AWS_DEPLOYMENT_SUCCESS.md)

### 🌐 Render (PaaS)

See [Deploying to Render](#deploying-to-render) section below.

## API Endpoints

### Health Check
```
GET /api/health
```
Returns the service health status.

### Text Analysis
```
POST /api/analyze
Content-Type: application/json

{
  "text": "Your text here"
}
```
Analyzes the provided text and returns metrics.

### Prediction
```
POST /api/predict
Content-Type: application/json

{
  "input": "Your input here"
}
```
Makes AI predictions based on the input.

## Deploying to Render

### Step 1: Prepare Your Repository

1. Initialize a git repository (if not already done):
```bash
git init
git add .
git commit -m "Initial commit: Vervium CloudAI app"
```

2. Push to GitHub/GitLab/Bitbucket:
```bash
git remote add origin <your-repo-url>
git branch -M main
git push -u origin main
```

### Step 2: Deploy on Render

1. **Sign up/Login to Render**
   - Go to [https://render.com](https://render.com)
   - Sign up or log in with your GitHub/GitLab account

2. **Create a New Web Service**
   - Click "New +" button
   - Select "Web Service"
   - Connect your repository

3. **Configure the Service**
   - **Name**: `vervium-cloudai` (or your preferred name)
   - **Region**: Choose closest to your users
   - **Branch**: `main`
   - **Runtime**: `Python 3`
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `gunicorn app:app` (should be auto-detected from Procfile)

4. **Environment Variables** (Optional)
   - Add `SECRET_KEY` with a secure random string
   - Example: `SECRET_KEY=your-secure-random-key-here`

5. **Select Plan**
   - Choose "Free" for testing or "Starter" for production

6. **Deploy**
   - Click "Create Web Service"
   - Render will build and deploy your application
   - Wait for the deployment to complete (usually 2-5 minutes)

7. **Access Your App**
   - Once deployed, Render provides a URL like: `https://vervium-cloudai.onrender.com`
   - Your app is now live!

### Step 3: Verify Deployment

Test the health endpoint:
```bash
curl https://your-app-name.onrender.com/api/health
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| PORT | Port to run the application | 5000 |
| SECRET_KEY | Flask secret key for sessions | dev-secret-key-change-in-production |

## Project Structure

```
.
├── app.py                      # Main Flask application
├── requirements.txt            # Python dependencies
├── Dockerfile                  # Docker configuration (port 8080)
├── docker-compose.yml          # Docker Compose setup
├── Procfile                    # Process file for Render
├── runtime.txt                 # Python version specification
├── templates/
│   └── index.html             # Frontend UI
├── k8s/                       # Kubernetes manifests
│   ├── deployment.yaml        # K8s deployment (3 replicas)
│   ├── service.yaml           # NodePort service (30080)
│   ├── configmap.yaml         # Configuration
│   ├── secret.yaml            # Secrets
│   ├── ingress.yaml           # Ingress (optional)
│   └── hpa.yaml               # Auto-scaling (optional)
├── deploy-k8s.sh              # Automated K8s deployment
├── cleanup-k8s.sh             # K8s cleanup script
├── deploy-to-ec2.sh           # AWS EC2 deployment
├── create-ami.sh              # AMI creation script
├── KUBERNETES_README.md        # K8s overview
├── KUBERNETES_QUICK_START.md  # K8s quick guide
├── KUBERNETES_SETUP.md        # K8s setup guide
├── DOCKER_DEPLOYMENT.md       # Docker full guide
├── AWS_DEPLOYMENT_SUCCESS.md  # AWS deployment info
└── README.md                  # This file
```

## Production Considerations

1. **Security**
   - Set a strong `SECRET_KEY` environment variable
   - Enable HTTPS (Render provides this automatically)
   - Add rate limiting for API endpoints

2. **Monitoring**
   - Use Render's built-in monitoring
   - Set up health check alerts
   - Monitor response times and errors

3. **Scaling**
   - Render automatically scales based on traffic
   - Consider upgrading to paid plans for better performance

4. **CI/CD**
   - Render automatically deploys on git push
   - Set up staging environments for testing

## Troubleshooting

### App won't start
- Check Render logs in the dashboard
- Verify all dependencies are in requirements.txt
- Ensure Procfile is correctly configured

### Port binding issues
- Make sure your app binds to `0.0.0.0` and uses `PORT` environment variable
- Check: `app.run(host='0.0.0.0', port=int(os.environ.get('PORT', 5000)))`

### Build failures
- Verify Python version in runtime.txt is supported by Render
- Check for any missing dependencies

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Documentation Index

### Quick Start Guides
- **[START_HERE.md](START_HERE.md)** - Complete project overview
- **[QUICK_START.md](QUICK_START.md)** - Get started in 5 minutes
- **[DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md)** - Deployment checklist

### Docker
- **[DOCKER_QUICK_START.md](DOCKER_QUICK_START.md)** - Docker in 3 steps
- **[DOCKER_DEPLOYMENT.md](DOCKER_DEPLOYMENT.md)** - Complete Docker guide
- **[DOCKER_PORT_8080.md](DOCKER_PORT_8080.md)** - Port 8080 configuration
- **[DOCKER_CLEANUP.md](DOCKER_CLEANUP.md)** - Cleanup instructions

### Kubernetes
- **[KUBERNETES_README.md](KUBERNETES_README.md)** - K8s overview
- **[KUBERNETES_SETUP.md](KUBERNETES_SETUP.md)** - Setup Docker Desktop/Minikube
- **[KUBERNETES_QUICK_START.md](KUBERNETES_QUICK_START.md)** - Deploy in 5 minutes
- **[KUBERNETES_DEPLOYMENT.md](KUBERNETES_DEPLOYMENT.md)** - Complete reference

### AWS
- **[AWS_DEPLOYMENT_SUCCESS.md](AWS_DEPLOYMENT_SUCCESS.md)** - EC2 deployment
- **[CREATE_AMI_GUIDE.md](CREATE_AMI_GUIDE.md)** - Create custom AMI
- **[AMI_QUICK_START.md](AMI_QUICK_START.md)** - AMI quick guide

### General
- **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)** - Complete deployment guide
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Project summary
- **[COMMANDS.md](COMMANDS.md)** - Useful commands

## Support

For issues and questions:
- Check project documentation above
- Review Kubernetes docs: [https://kubernetes.io/docs/](https://kubernetes.io/docs/)
- Check Docker docs: [https://docs.docker.com/](https://docs.docker.com/)
- Review Flask documentation: [https://flask.palletsprojects.com](https://flask.palletsprojects.com)

## GitHub Repository

**Repository**: https://github.com/prakashkonangi543/vervium-cloudai

---

Built with ❤️ using Flask | Deployable on Render, AWS EC2, Docker, and Kubernetes
