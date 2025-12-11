# DatePrep 💬❤️

**Preply for Dating** — Practice first date conversations with AI-powered video chat.

DatePrep helps you prepare for first dates by letting you practice conversations with realistic AI personas. Upload your date's profile, get personalized talking points, and have a live video conversation to build your confidence.

## ✨ Features

- **📸 Profile Scouting** — Upload a dating profile screenshot to get AI-generated insights about your date
- **💡 Conversation Strategy** — Receive personalized talking points and tips before your practice session
- **🎥 AI Video Chat** — Practice with a realistic AI persona powered by [Anam AI](https://www.anam.ai/)
- **⏱️ Timed Sessions** — Set practice duration from 30 seconds to 10 minutes
- **📊 Performance Report** — Get ratings and suggestions to improve your conversation skills
- **🔄 Practice Again** — Retry with the same profile or try a new one

## 📱 Screenshots

| Onboarding | Profile Upload | Strategy |
|:---:|:---:|:---:|
| *Welcome screen* | *Upload date's profile* | *Get talking points* |

| Conversation | Report |
|:---:|:---:|
| *Live AI video chat* | *Performance feedback* |

## 🛠️ Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- [Anam AI](https://www.anam.ai/) API Key

## 🚀 Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/DatePrep.git
   cd DatePrep
   ```

2. **Open in Xcode**
   ```bash
   open DatePrep.xcodeproj
   ```

3. **Set up your secrets** (API keys and endpoints):
   ```bash
   cd DatePrep/Config
   cp Secrets.example.swift Secrets.swift
   ```
   
   Then edit `Secrets.swift` with your values:
   ```swift
   enum Secrets {
       // Your backend API
       static let apiBaseURL = "https://your-server.com"
       
       // Get from https://www.anam.ai/
       static let anamAPIKey = "YOUR_ANAM_API_KEY"
       static let anamAvatarId = "YOUR_AVATAR_ID"
       static let anamVoiceId = "YOUR_VOICE_ID"
       static let anamLlmId = "YOUR_LLM_ID"
       
       // Your display name
       static let defaultUserName = "Your Name"
   }
   ```
   
   > ⚠️ `Secrets.swift` is gitignored and will NOT be committed to version control.

4. **Enable HTTP (for local development only)**
   - Select DatePrep target → Info tab
   - Add `App Transport Security Settings` → `Allow Arbitrary Loads` = YES

5. **Build and run** on your device or simulator

## 🏗️ Architecture

```
DatePrep/
├── Config/
│   ├── Secrets.swift           # 🔒 Your API keys (gitignored)
│   └── Secrets.example.swift   # Template for secrets
├── Models/
│   ├── AppState.swift          # App-wide state management
│   ├── ScoutingResponse.swift  # Profile analysis response
│   └── ReportResponse.swift    # Conversation report response
├── Views/
│   ├── OnboardingView.swift    # Welcome screen
│   ├── ProfileUploadView.swift # Photo picker & upload
│   ├── StrategyView.swift      # Talking points display
│   ├── ConversationView.swift  # Timer & video chat container
│   ├── AnamWebView.swift       # Anam AI WebView integration
│   ├── LoadingReportView.swift # Post-conversation loading
│   └── ReportView.swift        # Performance report
├── Components/
│   ├── PrimaryButton.swift     # Styled CTA button
│   ├── SecondaryButton.swift   # Secondary action button
│   ├── RadarChartView.swift    # Pentagon rating chart
│   └── TimerDisplayView.swift  # Countdown timer
├── Services/
│   ├── APIService.swift        # Backend API calls
│   └── AnamConfig.swift        # Anam AI configuration
└── Theme/
    └── AppColors.swift         # Color palette & gradients
```

## 🔌 API Endpoints

### POST `/scouting`
Upload a profile image for analysis.

**Request:**
```json
{
  "image": "<base64 encoded image>"
}
```

**Response:**
```json
{
  "name": "Sarah",
  "background": "28-year-old graphic designer...",
  "talking_points": ["Ask about hiking", "Discuss photography", ...]
}
```

### POST `/report`
Submit conversation data for feedback.

**Request:**
```json
{
  "emotion_description": "User appeared engaged...",
  "conversation": "Sarah: Hi!\nPaul: Hello!"
}
```

**Response:**
```json
{
  "ratings": {
    "Active_Listening": 4,
    "Humor": 3,
    "Authenticity": 5,
    "Conversation_Flow": 4,
    "Confidence": 3
  },
  "suggestion": "Great job! Try asking more follow-up questions..."
}
```

## 🎨 Tech Stack

- **SwiftUI** — Modern declarative UI framework
- **Swift Observation** — State management with `@Observable`
- **WKWebView** — Anam AI SDK integration
- **PhotosUI** — Native photo picker
- **Async/Await** — Modern concurrency

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Anam AI](https://www.anam.ai/) for the conversational AI video streaming SDK
- Built with ❤️ for anyone looking to build confidence in dating

---

**Note:** This app is for practice purposes only. Always be your authentic self on real dates! 🌟

