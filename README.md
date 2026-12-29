# AI Assistant Universe – Version 2

Hybrid Android Personal AI Assistant built with **Flutter**, **Kotlin Foreground Service**, and **Python FastAPI**.

## Assistants
- **JARVIS** (`Hey JARVIS`) – Blue + Golden theme, calm & logical
- **SPIDEY** (`Hey SPIDEY`) – Red + Blue theme, energetic & witty
- **ULTRON** (`Hey ULTRON`) – Dark + Red theme, analytical & direct
- **NOVA** (`Hey NOVA`) – Purple + Cyan theme, modern & balanced

## Important Notes
- **Voices:** Uses dynamic Android TTS (`flutter_tts`) voices, pitch, rate, and volume (no actor/copyrighted voice imitation).
- **Wake Words:** Picovoice Porcupine integration scaffolded in `WakeWordService.kt`. Obtain `.ppn` models from Picovoice Console and keep `AccessKey` out of GitHub source code.
- **Android 10/11 (MIUI):** Foreground microphone service requires runtime `RECORD_AUDIO` permission. OEM battery killers or Force Stop can still stop background listening.

## Backend Setup
```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn main:app --host 0.0.0.0 --port 8000
