# Quick Start Guide

Get the Voice-to-Text application running in 5 minutes!

## Prerequisites

Before you begin, ensure you have:
- ✅ A running vLLM server with Whisper model
- ✅ Python 3.12+ installed
- ✅ 5 minutes of your time

## Option 1: Automated Setup (Recommended)

### Using the Quick Start Script

```bash
# 1. Run the setup script
./run-local.sh

# 2. Edit .env if needed (the script will create it for you)
# 3. Access the app at http://localhost:7860
```

That's it! The script handles everything automatically.

## Option 2: Using Makefile

```bash
# 1. Install dependencies and run
make dev

# Access the app at http://localhost:7860
```

## Option 3: Manual Setup

```bash
# 1. Create virtual environment
python3 -m venv venv
source venv/bin/activate

# 2. Install dependencies
pip install -r requirements.txt

# 3. Configure environment
cp .env.example .env
# Edit .env with your vLLM server details

# 4. Run the application
python app.py

# Access at http://localhost:7860
```

## Option 4: Container (Podman/Docker)

```bash
# 1. Build the image
podman build -t voice-to-text:latest -f Containerfile .

# 2. Run the container
podman run -d \
  --name voice-to-text \
  -p 7860:7860 \
  -e MODEL_URL=http://your-vllm-server:8000/v1 \
  voice-to-text:latest

# 3. Access at http://localhost:7860
```

Or use the Makefile:
```bash
make build-container
make run-container
```

### Push to Quay.io (Optional)

```bash
# Build, tag, and push to Quay.io
make push-quay

# Or manually
podman login quay.io
podman tag voice-to-text:latest quay.io/<username>/voice-to-text:latest
podman push quay.io/<username>/voice-to-text:latest
```

See [README.md](README.md#pushing-to-quayio-registry) for detailed instructions.

## Configuration

Edit `.env` file to configure:

```bash
# Your vLLM server endpoint
MODEL_URL=http://your-vllm-server:8000/v1

# Model name (must match what vLLM is serving)
MODEL_NAME=RedHatAI/whisper-large-v3-turbo-quantized.w4a16

# API key (if required)
API_KEY=EMPTY
```

## Verify It's Working

1. Open browser: `http://localhost:7860`
2. Click the microphone icon
3. Record a short message: "Hello, this is a test"
4. Click "Transcribe"
5. See your text appear!

## Troubleshooting

**Can't connect to vLLM?**
```bash
# Test your vLLM server
curl http://your-vllm-server:8000/v1/models
```

**Port 7860 already in use?**
```bash
# Change port in .env
SERVER_PORT=8080
```

**Dependencies failing?**
```bash
# Upgrade pip first
pip install --upgrade pip
pip install -r requirements.txt
```

## Next Steps

- 📖 Read the full [README.md](README.md) for detailed documentation
- 🚀 Deploy to OpenShift - see [README.md](README.md#openshift-deployment)
- 🔧 Customize the UI in `app.py`
- 📊 Add monitoring and logging

## Useful Commands

```bash
# View all available commands
make help

# Clean temporary files
make clean

# Stop container
make stop-container

# View logs
make logs
```

## Getting Help

- Check application logs for errors
- Verify vLLM server is accessible
- Review [README.md](README.md) for detailed troubleshooting
- Check environment variables are set correctly

Happy transcribing! 🎤✨
