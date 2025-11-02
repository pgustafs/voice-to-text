# Voice-to-Text Application Containerfile
# Based on Red Hat Enterprise Linux 10 (RHEL10)
# Optimized for local development and testing with Podman

# Use RHEL10 Python 3.12 minimal base image
FROM ubi10/python-312-minimal:latest

# Metadata labels following OCI standards
LABEL name="voice-to-text" \
      version="1.0" \
      description="Voice-to-Text transcription application using Gradio and Whisper" \
      maintainer="your-email@example.com" \
      io.k8s.description="Voice-to-Text transcription with Gradio and vLLM" \
      io.k8s.display-name="Voice to Text App" \
      io.openshift.tags="python,gradio,whisper,ai,transcription"

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    MODEL_URL=http://localhost:8000/v1 \
    MODEL_NAME=RedHatAI/whisper-large-v3-turbo-quantized.w4a16 \
    API_KEY=EMPTY \
    SERVER_PORT=7860 \
    SERVER_HOST=0.0.0.0

# Set working directory
WORKDIR /app

# Switch to root to install system dependencies
USER 0

# Install system dependencies required for audio processing
# Using microdnf for minimal image size
RUN microdnf install -y \
    libsndfile \
    gcc \
    python3-devel \
    && microdnf clean all \
    && rm -rf /var/cache/yum

# Copy requirements file first for better layer caching
COPY --chown=1001:0 requirements.txt .

# Upgrade pip and install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY --chown=1001:0 app.py .

# Create directory for temporary audio files
RUN mkdir -p /app/temp && \
    chown -R 1001:0 /app && \
    chmod -R g=u /app

# Switch to non-root user (default Python UBI user)
USER 1001

# Expose the Gradio default port
EXPOSE 7860

# Health check to ensure the application is running
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:7860').read()" || exit 1

# Run the application
CMD ["python", "app.py"]
