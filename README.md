# Axo - macOS Menu Bar Self-Talk Companion

A privacy-first macOS menu bar app that monitors typing, detects self-critical language patterns locally, and gently prompts reframing with Claude API assistance.

## Features

- **Privacy-First Design**: All text monitoring and pattern detection happens 100% locally on your device
- **Gentle Intervention**: Non-intrusive floating bubble appears near cursor when self-critical language is detected
- **Smart Detection**: Uses regex patterns + Apple NLP sentiment analysis for accurate detection
- **AI-Powered Reframing**: Optional Claude API integration for compassionate reframe suggestions
- **Menu Bar Only**: Runs quietly in your menu bar without a dock icon

## Requirements

- macOS 13.0 or later
- Xcode 15.0 or later (for building)
- Anthropic API key (optional, for AI-powered suggestions)

## Installation

1. Clone or download the project
2. Open `Axo.xcodeproj` in Xcode
3. Build and run (Cmd+R)
4. Grant Accessibility permission when prompted

## Usage

### First Launch
1. When Axo launches, you'll see a heart icon in your menu bar
2. Click the icon to access the menu
3. Grant Accessibility permission to enable keyboard monitoring

### Pattern Detection
Axo detects self-critical language patterns including:
- **Absolute negatives**: "I always mess up", "I never get it right"
- **Self-labeling**: "I'm so stupid", "I'm such a failure"
- **Self-blame**: "It's all my fault", "I should have known better"
- **Catastrophizing**: "Nothing I do is good enough"
- **Worthlessness**: "I hate myself", "What's wrong with me"

### When Detection Occurs
1. A small heart bubble appears near your cursor
2. After 3 seconds, it expands showing the detected phrase
3. Click "Yes, help me" to get reframe suggestions
4. Click "Dismiss" to close the bubble
5. If ignored, the bubble fades after 8 seconds

### AI Reframe Suggestions
1. Open Settings from the menu bar
2. Go to the API tab
3. Enter your Anthropic API key
4. When detected, click "Help me" to get AI-powered suggestions

## Privacy

- **Local Processing**: All keyboard monitoring and pattern detection happens on your device
- **No Persistent Storage**: Text is stored in a rolling 500-character buffer that is never saved to disk
- **Opt-in API**: The Claude API is only called when you explicitly click "Help me"
- **Secure Storage**: API keys are stored in macOS Keychain

## Project Structure

```
Axo/
├── App/
│   ├── AxoApp.swift            # Main entry with MenuBarExtra
│   ├── AppDelegate.swift       # Panel management
│   └── AppState.swift          # Observable state manager
│
├── Core/
│   ├── KeyboardMonitor/
│   │   ├── GlobalKeyboardMonitor.swift
│   │   ├── TextBuffer.swift
│   │   └── PermissionManager.swift
│   │
│   ├── PatternDetection/
│   │   ├── SelfCriticalPatternDetector.swift
│   │   ├── PatternLibrary.swift
│   │   └── DetectionResult.swift
│   │
│   └── Services/
│       ├── ClaudeAPIService.swift
│       └── KeychainService.swift
│
├── UI/
│   ├── MenuBar/MenuBarView.swift
│   ├── FloatingBubble/
│   │   ├── BubblePanel.swift
│   │   ├── BubbleContentView.swift
│   │   └── BubbleAnimationController.swift
│   ├── ReframeSheet/
│   │   ├── ReframeView.swift
│   │   └── SuggestionCard.swift
│   └── Settings/SettingsView.swift
│
└── Models/
    ├── DetectedPhrase.swift
    └── ReframeSuggestion.swift
```

## Technical Details

- **Keyboard Monitoring**: Uses CGEventTap with `.listenOnly` option (non-intercepting)
- **Floating Panel**: NSPanel with `.nonactivatingPanel` style (doesn't steal focus)
- **Pattern Detection**: Regex + Apple NLP sentiment analysis
- **API Integration**: Direct Anthropic API calls (no dependencies required)

## License

MIT License
