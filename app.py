"""
Voice-to-Text Application using Gradio and OpenAI API

This application provides a simple web interface for transcribing audio
using the Whisper model served by a vLLM server. It uses:
- Gradio 5.49 for the web interface
- OpenAI Python SDK with custom model endpoint
- RedHatAI/whisper-large-v3-turbo-quantized.w4a16 via vLLM

Environment Variables:
- MODEL_URL: URL of the vLLM server (default: http://localhost:8000/v1)
- MODEL_NAME: Name of the Whisper model to use (default: RedHatAI/whisper-large-v3-turbo-quantized.w4a16)
- API_KEY: API key for the vLLM server (default: EMPTY)
- SERVER_PORT: Port for Gradio to listen on (default: 7860)
- SERVER_HOST: Host for Gradio to bind to (default: 0.0.0.0)
"""

import os
import logging
import json
from typing import Optional
import gradio as gr
from openai import AsyncOpenAI

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Configuration from environment variables
MODEL_URL = os.getenv("MODEL_URL", "https://whisper-large-v3-turbo-quantizedw4a16-models.apps.ai3.pgustafs.com/v1")
MODEL_NAME = os.getenv("MODEL_NAME", "whisper-large-v3-turbo-quantizedw4a16")
API_KEY = os.getenv("API_KEY", "EMPTY")
SERVER_PORT = int(os.getenv("SERVER_PORT", "7860"))
SERVER_HOST = os.getenv("SERVER_HOST", "0.0.0.0")

logger.info(f"Initializing application with MODEL_URL={MODEL_URL}, MODEL_NAME={MODEL_NAME}")

# Initialize OpenAI client once at module level
# This follows best practices from openai-agents-python examples
client = AsyncOpenAI(
    base_url=MODEL_URL,
    api_key=API_KEY,
)
logger.info("OpenAI client initialized successfully")


async def transcribe_audio(audio_path: Optional[str]) -> str:
    """
    Transcribe audio file to text using the Whisper model.

    Args:
        audio_path: Path to the audio file to transcribe

    Returns:
        str: Transcribed text or error message
    """
    if audio_path is None:
        return "Please provide an audio input (record or upload)."

    try:
        logger.info(f"Starting transcription for audio file: {audio_path}")

        # Use OpenAI's audio transcription API (compatible with vLLM Whisper)
        with open(audio_path, "rb") as audio_file:
            transcription = await client.audio.transcriptions.create(
                model=MODEL_NAME,
                file=audio_file,
                response_format="text"
            )

        logger.info("Transcription completed successfully")

        # Handle case where response is JSON string instead of plain text
        if isinstance(transcription, str):
            try:
                # Try to parse as JSON and extract text field
                data = json.loads(transcription)
                if isinstance(data, dict) and "text" in data:
                    return data["text"]
            except json.JSONDecodeError:
                # Not JSON, return as-is
                pass

        return transcription

    except FileNotFoundError:
        error_msg = f"Audio file not found: {audio_path}"
        logger.error(error_msg)
        return f"Error: {error_msg}"

    except Exception as e:
        error_msg = f"Error during transcription: {str(e)}"
        logger.error(error_msg, exc_info=True)
        return f"Error: {error_msg}"


def create_interface() -> gr.Blocks:
    """
    Create the Gradio interface for the voice-to-text application.

    Returns:
        gr.Blocks: Configured Gradio interface
    """
    with gr.Blocks(
        title="Voice to Text Transcription",
        theme=gr.themes.Soft()
    ) as interface:

        gr.Markdown("""
        # 🎤 Voice to Text Transcription

        Upload an audio file or record directly to transcribe speech to text.
        Powered by Whisper model via vLLM.
        """)

        # Display current configuration
        with gr.Accordion("📋 Configuration", open=False):
            gr.Markdown(f"""
            **Model:** `{MODEL_NAME}`
            **Server:** `{MODEL_URL}`
            **Status:** Ready
            """)

        with gr.Row():
            with gr.Column():
                # Audio input component
                audio_input = gr.Audio(
                    sources=["microphone", "upload"],
                    type="filepath",
                    label="Audio Input",
                    format="wav"
                )

                # Transcribe button
                transcribe_btn = gr.Button(
                    "🚀 Transcribe",
                    variant="primary",
                    size="lg"
                )

            with gr.Column():
                # Output textbox
                output_text = gr.Textbox(
                    label="Transcription",
                    placeholder="Your transcription will appear here...",
                    lines=10,
                    max_lines=20
                )

        # Examples section
        gr.Markdown("### 💡 Tips")
        gr.Markdown("""
        - Use the microphone button to record directly
        - Upload audio files in common formats (WAV, MP3, etc.)
        - Clear audio quality improves transcription accuracy
        """)

        # Connect the transcribe button to the function
        transcribe_btn.click(
            fn=transcribe_audio,
            inputs=audio_input,
            outputs=output_text,
            api_name="transcribe"
        )

        # Also allow pressing Enter to transcribe
        audio_input.upload(
            fn=transcribe_audio,
            inputs=audio_input,
            outputs=output_text
        )

    return interface


def main():
    """
    Main function to launch the Gradio application.
    """
    logger.info("Starting Voice-to-Text application")

    # Create and launch the interface
    interface = create_interface()

    interface.launch(
        server_name=SERVER_HOST,
        server_port=SERVER_PORT,
        share=False,
        show_error=True
    )


if __name__ == "__main__":
    main()
