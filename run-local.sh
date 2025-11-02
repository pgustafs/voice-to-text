#!/bin/bash
# Quick start script for local development
# This script sets up the environment and runs the application

set -e

echo "🚀 Voice-to-Text Application - Local Setup"
echo "==========================================="

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3.12 or higher."
    exit 1
fi

echo "✅ Python found: $(python3 --version)"

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
    echo "✅ Virtual environment created"
else
    echo "✅ Virtual environment already exists"
fi

# Activate virtual environment
echo "🔧 Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo "⬆️  Upgrading pip..."
pip install --upgrade pip --quiet

# Install dependencies
echo "📥 Installing dependencies..."
pip install -r requirements.txt --quiet

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "⚠️  .env file not found"
    echo "📝 Creating .env from .env.example..."
    cp .env.example .env
    echo "✅ .env file created"
    echo ""
    echo "⚠️  IMPORTANT: Please edit .env file with your vLLM server details"
    echo "   Default values are set, but you may need to update MODEL_URL"
    echo ""
    read -p "Press Enter to continue or Ctrl+C to exit and edit .env first..."
fi

# Load environment variables
if [ -f ".env" ]; then
    echo "🔐 Loading environment variables from .env..."
    export $(cat .env | grep -v '^#' | xargs)
fi

# Display configuration
echo ""
echo "📋 Current Configuration:"
echo "   MODEL_URL: ${MODEL_URL:-http://localhost:8000/v1}"
echo "   MODEL_NAME: ${MODEL_NAME:-RedHatAI/whisper-large-v3-turbo-quantized.w4a16}"
echo "   SERVER_PORT: ${SERVER_PORT:-7860}"
echo ""

# Run the application
echo "🎤 Starting Voice-to-Text application..."
echo "   Access the web interface at: http://localhost:${SERVER_PORT:-7860}"
echo ""
python app.py
