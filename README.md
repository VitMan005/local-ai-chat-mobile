# 🤖 Local AI Chat — Mobile App

A cross-platform mobile AI chat app (Android & iOS) built with **Flutter**, powered by **Ollama** running locally on your device or network. No cloud, no API keys, 100% private.

## Features
- 💬 Clean dark chat UI with Markdown support
- 🧠 Connects to any Ollama model (Llama, Mistral, Phi, Gemma, etc.)
- ⚙️ Settings screen to configure server URL & model
- 📋 Auto-fetches available models from your Ollama server
- 📱 Works on Android & iOS

## Setup

### 1. Install Flutter
Download from https://flutter.dev

### 2. Install Ollama
Download from https://ollama.com, then pull a model:
```bash
ollama pull llama3
```

### 3. Start Ollama server (accessible on your network)
```bash
OLLAMA_HOST=0.0.0.0 ollama serve
```

### 4. Run the app
```bash
cd local-ai-chat-mobile
flutter pub get
flutter run
```

### 5. Configure in the app
Go to **Settings** tab and set the server URL to your machine's local IP:
```
http://192.168.1.x:11434
```
> On Android emulator use `http://10.0.2.2:11434`

## Project Structure
```
lib/
├── main.dart                  # App entry point
├── models/
│   └── message.dart           # Message model
├── screens/
│   ├── chat_screen.dart       # Main chat UI
│   └── settings_screen.dart   # Server & model config
└── services/
    └── ollama_service.dart    # Ollama API calls
```

## Build for release
```bash
# Android APK
flutter build apk --release

# iOS (requires Mac + Xcode)
flutter build ios --release
```
