# Voice-to-Text Transcription Application

A simple and efficient voice-to-text transcription application built with Gradio 5.49 and OpenAI Python SDK, using the Whisper model served by vLLM.

## Features

- 🎤 **Audio Input**: Record directly via microphone or upload audio files
- 🚀 **Fast Transcription**: Powered by RedHat AI's quantized Whisper model
- 🌐 **Web Interface**: Clean, user-friendly Gradio interface
- 🔧 **Configurable**: Environment-based configuration for flexibility
- 📦 **Container-Ready**: Podman/Docker support with Red Hat UBI10
- ☸️ **OpenShift Compatible**: Production-ready deployment manifests

## Architecture

```
┌─────────────────┐      ┌──────────────────┐      ┌─────────────────┐
│   Gradio UI     │─────▶│   Application    │─────▶│  vLLM Server    │
│  (Port 7860)    │      │   (app.py)       │      │   (Whisper)     │
└─────────────────┘      └──────────────────┘      └─────────────────┘
```

The application uses:
- **Gradio 5.49**: Provides the web interface for audio input/output
- **OpenAI Python SDK**: Connects to OpenAI-compatible API endpoints (vLLM)
- **vLLM**: Serves the Whisper model for transcription
- **Whisper Model**: `RedHatAI/whisper-large-v3-turbo-quantized.w4a16`

## Prerequisites

### For Local Development

- Python 3.12 or higher
- pip package manager
- Access to a vLLM server running Whisper model

### For Container Deployment

- Podman 4.0+ or Docker
- Red Hat UBI10 base image access

### For OpenShift Deployment

- OpenShift Container Platform 4.x
- `oc` CLI tool
- Appropriate permissions to create resources

## Installation

### Local Development

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd voice-to-text
   ```

2. **Create a virtual environment**:
   ```bash
   python3 -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment variables**:
   ```bash
   cp .env.example .env
   # Edit .env with your vLLM server details
   ```

5. **Run the application**:
   ```bash
   python app.py
   ```

6. **Access the interface**:
   Open your browser to `http://localhost:7860`

### Container Deployment with Podman

1. **Build the container image**:
   ```bash
   podman build -t voice-to-text:latest -f Containerfile .
   ```

2. **Run the container**:
   ```bash
   podman run -d \
     --name voice-to-text \
     -p 7860:7860 \
     -e MODEL_URL=http://your-vllm-server:8000/v1 \
     -e MODEL_NAME=RedHatAI/whisper-large-v3-turbo-quantized.w4a16 \
     -e API_KEY=EMPTY \
     voice-to-text:latest
   ```

3. **View logs**:
   ```bash
   podman logs -f voice-to-text
   ```

4. **Stop the container**:
   ```bash
   podman stop voice-to-text
   podman rm voice-to-text
   ```

### Pushing to Quay.io Registry

After building your container image with Podman, you can push it to Quay.io for sharing or deployment:

1. **Build the container image** (if not already built):
   ```bash
   podman build -t voice-to-text:latest -f Containerfile .
   ```

2. **Login to Quay.io**:
   ```bash
   podman login quay.io
   # Enter your Quay.io username and password/token
   ```

3. **Tag the image for Quay**:
   ```bash
   podman tag voice-to-text:latest quay.io/<your-username>/voice-to-text:latest

   # You can also use specific version tags
   podman tag voice-to-text:latest quay.io/<your-username>/voice-to-text:v1.0.0
   ```

4. **Push the image to Quay**:
   ```bash
   podman push quay.io/<your-username>/voice-to-text:latest

   # If pushing multiple tags
   podman push quay.io/<your-username>/voice-to-text:v1.0.0
   ```

5. **Verify the push**:
   - Visit `https://quay.io/repository/<your-username>/voice-to-text`
   - Ensure the image is visible (make public if needed)

6. **Pull and use your image**:
   ```bash
   podman pull quay.io/<your-username>/voice-to-text:latest
   podman run -d -p 7860:7860 \
     -e MODEL_URL=http://your-vllm-server:8000/v1 \
     quay.io/<your-username>/voice-to-text:latest
   ```

**Using the Makefile**:
```bash
# Quick push to Quay (prompts for username)
make push-quay

# Or set environment variables
QUAY_USERNAME=your-username make push-quay
```

**Tips**:
- Use robot accounts for CI/CD pipelines (Settings > Robot Accounts in Quay)
- Create multiple tags for versioning: `latest`, `v1.0.0`, `stable`
- Make repository public for easy pulling, or keep private and use credentials
- For automated builds, link your Git repository to Quay for auto-builds

### OpenShift Deployment

1. **Login to OpenShift**:
   ```bash
   oc login <your-openshift-cluster>
   ```

2. **Create a new project** (optional):
   ```bash
   oc new-project voice-to-text
   ```

3. **Build and push the image**:
   ```bash
   # Using OpenShift's internal registry
   podman build -t voice-to-text:latest -f Containerfile .
   podman tag voice-to-text:latest \
     image-registry.openshift-image-registry.svc:5000/$(oc project -q)/voice-to-text:latest

   # Login to OpenShift registry
   podman login -u $(oc whoami) -p $(oc whoami -t) \
     default-route-openshift-image-registry.apps.<your-cluster-domain>

   # Push the image
   podman push image-registry.openshift-image-registry.svc:5000/$(oc project -q)/voice-to-text:latest
   ```

4. **Update the deployment manifest**:
   Edit `openshift-deployment.yaml` and update:
   - ConfigMap: Set your vLLM server URL and model name
   - Deployment: Update the image reference with your namespace

5. **Deploy to OpenShift**:
   ```bash
   oc apply -f openshift-deployment.yaml
   ```

6. **Get the application URL**:
   ```bash
   oc get route voice-to-text -o jsonpath='{.spec.host}'
   ```

7. **Monitor the deployment**:
   ```bash
   oc get pods -w
   oc logs -f deployment/voice-to-text
   ```

## Configuration

All configuration is done via environment variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `MODEL_URL` | URL of the vLLM server endpoint | `http://localhost:8000/v1` |
| `MODEL_NAME` | Name of the Whisper model | `RedHatAI/whisper-large-v3-turbo-quantized.w4a16` |
| `API_KEY` | API key for vLLM authentication | `EMPTY` |
| `SERVER_PORT` | Port for Gradio web interface | `7860` |
| `SERVER_HOST` | Host to bind the server | `0.0.0.0` |

## Usage

### Web Interface

1. Navigate to the application URL (e.g., `http://localhost:7860`)
2. Choose your input method:
   - **Record**: Click the microphone icon to record audio
   - **Upload**: Click the upload button to select an audio file
3. Click **Transcribe** to process the audio
4. View the transcribed text in the output box

### API Access

The application exposes a Gradio API endpoint:

```python
from gradio_client import Client

client = Client("http://localhost:7860")
result = client.predict(
    audio_path="/path/to/audio.wav",
    api_name="/transcribe"
)
print(result)
```

## Project Structure

```
voice-to-text/
├── app.py                      # Main application code
├── requirements.txt            # Python dependencies
├── Containerfile              # Podman/Docker container definition
├── openshift-deployment.yaml  # OpenShift deployment manifests
├── .env.example              # Environment variables template
└── README.md                 # This file
```

## Technical Details

### Application Flow

1. User provides audio input (microphone or file upload)
2. Audio file is saved temporarily by Gradio
3. Application reads the audio file
4. Audio is sent to vLLM server via OpenAI-compatible API
5. Whisper model transcribes the audio
6. Transcription is displayed in the UI

### Security Considerations

- Container runs as non-root user (UID 1001)
- Security contexts applied for both Pod and Container
- TLS termination at OpenShift Route level
- Secrets used for sensitive configuration
- No privilege escalation allowed

### Resource Requirements

**Minimum**:
- CPU: 500m
- Memory: 512Mi

**Recommended**:
- CPU: 2 cores
- Memory: 2Gi

## Troubleshooting

### Common Issues

**Issue**: "Error during transcription: Connection refused"
- **Solution**: Verify vLLM server is running and accessible at `MODEL_URL`
- Check network connectivity: `curl $MODEL_URL`

**Issue**: "Model not found"
- **Solution**: Ensure `MODEL_NAME` matches the model served by vLLM
- Verify with: `curl $MODEL_URL/models`

**Issue**: Container fails to start
- **Solution**: Check logs: `podman logs voice-to-text`
- Verify all environment variables are set correctly

**Issue**: OpenShift pod crash loop
- **Solution**: Check pod logs: `oc logs -f deployment/voice-to-text`
- Verify ConfigMap and Secret are created: `oc get cm,secret`
- Check resource limits: `oc describe pod <pod-name>`

### Debug Mode

Enable debug logging by modifying `app.py`:

```python
logging.basicConfig(level=logging.DEBUG)
```

### Health Checks

**Liveness**: Application responds to HTTP requests
**Readiness**: Application is ready to accept traffic

Test manually:
```bash
curl http://localhost:7860
```

## Development

### Running Tests

```bash
# Install development dependencies
pip install pytest pytest-asyncio

# Run tests (add your test files)
pytest tests/
```

### Code Style

The project follows PEP 8 guidelines. Format code with:

```bash
pip install black
black app.py
```

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## vLLM Server Setup

This application requires a vLLM server running the Whisper model. Example setup:

```bash
# Install vLLM
pip install vllm

# Start vLLM server with Whisper model
python -m vllm.entrypoints.openai.api_server \
  --model RedHatAI/whisper-large-v3-turbo-quantized.w4a16 \
  --port 8000
```

For production deployments, refer to [vLLM documentation](https://docs.vllm.ai/).

## License

[Add your license here]

## Support

For issues and questions:
- Create an issue in the repository
- Check existing documentation
- Review logs for error messages

## Acknowledgments

- [Gradio](https://www.gradio.app/) for the web interface framework
- [OpenAI](https://openai.com/) for the Python SDK and OpenAI-compatible API standard
- [vLLM](https://vllm.ai/) for efficient model serving
- [Red Hat](https://www.redhat.com/) for UBI base images
- OpenAI Whisper team for the transcription model
