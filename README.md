# SnapSearch AI

Turn any screenshot into GPT-powered research with OCR and AI integration.

## Features

- **Screenshot Capture**: Fullscreen capture interface similar to macOS screenshot tool
- **OCR Text Extraction**: Uses Apple's Vision framework for accurate text recognition
- **AI-Powered Analysis**: Integration with OpenAI GPT for:
  - Text summarization
  - Simplified explanations
  - Research and references
  - Translation
  - Custom questions
- **Chat Interface**: Interactive chat system to discuss extracted content
- **Native macOS App**: Built with SwiftUI for optimal performance

## Setup Instructions

### 1. OpenAI API Key

1. Get your OpenAI API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. Open `SnapSearchAI/OpenAIService.swift`
3. Replace `YOUR_OPENAI_API_KEY_HERE` with your actual API key:

```swift
private let apiKey = "sk-your-actual-api-key-here"
```

### 2. Build and Run

1. Open `SnapSearchAI.xcodeproj` in Xcode
2. Select your development team in the project settings
3. Build and run the project (⌘+R)

### 3. Permissions

The app will request the following permissions:
- **Screen Recording**: Required for screenshot capture
- **Camera Access**: For potential future camera integration

Make sure to grant these permissions when prompted.

## Usage

1. **Launch the App**: Click "Capture Screenshot" to start
2. **Select Area**: Drag to select the area you want to capture
3. **Capture**: Click the "Capture" button
4. **AI Analysis**: Use the preset buttons (Summarize, Explain, Research, Translate) or ask custom questions
5. **Chat**: Continue the conversation about the extracted text

## Technical Details

- **Frontend**: SwiftUI (macOS native)
- **OCR**: Apple VisionKit (VNRecognizeTextRequest)
- **AI**: OpenAI GPT-4 API
- **Minimum macOS**: 12.0+

## Security Notes

- The app runs without sandboxing to enable screen capture
- API keys are stored locally in the source code (for development)
- For production, consider using secure key storage solutions

## Troubleshooting

### Screen Capture Not Working
- Check System Preferences > Security & Privacy > Screen Recording
- Make sure SnapSearch AI is enabled

### API Errors
- Verify your OpenAI API key is correct
- Check your internet connection
- Ensure you have sufficient API credits

### Build Errors
- Make sure you're using Xcode 14+ with macOS 12+ deployment target
- Check that all dependencies are properly linked

## Future Enhancements

- Batch processing of multiple screenshots
- Web search integration for fact-checking
- Export functionality for chat history
- Quick Action integration for right-click screenshot processing
- Cross-platform support (iOS, Windows)