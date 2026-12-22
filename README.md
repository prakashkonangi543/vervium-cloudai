# Vervium CloudAI Application

A cloud-native AI application built with Flask and deployed on Render PaaS platform.

## Features

- 🤖 AI-powered text analysis
- ☁️ Cloud-native architecture
- ⚡ Fast and scalable
- 🔒 Secure API endpoints
- 📊 Health monitoring

## Tech Stack

- **Backend**: Flask (Python)
- **Web Server**: Gunicorn
- **Platform**: Render (PaaS)
- **Frontend**: HTML5, CSS3, Vanilla JavaScript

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

## Run Locally with Docker

### Prerequisites

- Docker Desktop or Docker Engine with the `docker` CLI

Build the image from the project root:

```bash
docker build -t vervium-cloudai .
```

Run the container and publish port 5000 on your machine:

```bash
docker run --rm --name vervium-cloudai -p 5000:5000 vervium-cloudai
```

Open `http://localhost:5000`. Check the health endpoint with:

```bash
curl http://localhost:5000/api/health
```

To stop the app, press `Ctrl+C` in the terminal running the container. The
container uses Gunicorn, runs as a non-root user, and includes a Docker health
check for `/api/health`. To pass configuration, set environment variables when
starting it, for example:

```bash
docker run --rm --name vervium-cloudai -p 5000:5000 \
  -e SECRET_KEY='replace-with-a-long-random-value' vervium-cloudai
```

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
├── app.py                 # Main Flask application
├── requirements.txt       # Python dependencies
├── Procfile              # Process file for Render
├── runtime.txt           # Python version specification
├── templates/
│   └── index.html        # Frontend UI
├── .gitignore           # Git ignore rules
└── README.md            # This file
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

## Support

For issues and questions:
- Check Render documentation: [https://render.com/docs](https://render.com/docs)
- Review Flask documentation: [https://flask.palletsprojects.com](https://flask.palletsprojects.com)

---

Built with ❤️ using Flask and deployed on Render PaaS
