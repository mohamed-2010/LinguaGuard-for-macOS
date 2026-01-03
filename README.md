# LinguaGuard for macOS

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS-blue?style=flat-square" alt="Platform">
  <img src="https://img.shields.io/badge/Swift-5.0-orange?style=flat-square" alt="Swift">
  <img src="https://img.shields.io/badge/SwiftUI-3.0-purple?style=flat-square" alt="SwiftUI">
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License">
</p>

A **security-first** macOS application demonstrating professional-grade SwiftUI architecture with language detection, auto-correct, and backend integration capabilities.

## 🌟 Features

### 🔐 Security Layer
- **Keychain Integration**: Secure token storage using macOS Keychain Services
- **CryptoKit Encryption**: AES-GCM encryption for sensitive data
- **Secure Storage**: High-level API combining Keychain + Encryption
- **License Validation**: Local and remote license verification
- **Secure Logout**: Complete data wipe with session revocation

### 🌍 Language Engine
- **Language Detection**: Real-time detection using NaturalLanguage framework
- **Auto-Correct**: Dictionary-based typo correction with Levenshtein distance
- **Multi-language Support**: Arabic, English, French, German, Spanish, and more
- **RTL/LTR Detection**: Automatic text direction detection

### 🔄 Backend Integration
- **Async/Await API Client**: Modern Swift concurrency
- **Token Refresh**: Automatic token refresh with retry logic
- **Device Registration**: Secure device ID generation with IOKit
- **Mock Mode**: Built-in mock responses for demo/testing

### 🖥️ User Interface
- **Modern SwiftUI**: Native macOS design language
- **Live Text Editor**: Real-time language detection and corrections
- **Security Dashboard**: Visual security status monitoring
- **Settings Window**: Comprehensive preferences with persistence

## 📁 Architecture

```
LinguaGuard for macOS/
├── Core/
│   ├── Security/
│   │   ├── KeychainService.swift      # Keychain wrapper
│   │   ├── CryptoService.swift        # AES-GCM encryption
│   │   ├── SecureStorage.swift        # High-level secure API
│   │   └── SecurityModels.swift       # Data models
│   │
│   ├── Networking/
│   │   ├── APIClient.swift            # Async HTTP client
│   │   ├── AuthInterceptor.swift      # Token refresh
│   │   ├── DeviceRegistration.swift   # Device ID
│   │   ├── NetworkModels.swift        # Request/Response models
│   │   └── Endpoints.swift            # API endpoints
│   │
│   ├── Language/
│   │   ├── LanguageDetector.swift     # NaturalLanguage integration
│   │   ├── AutoCorrectEngine.swift    # Typo correction
│   │   ├── TextProcessor.swift        # Async processing pipeline
│   │   └── LanguageModels.swift       # Data models
│   │
│   └── System/
│       ├── AppSandbox.swift           # Sandbox utilities
│       ├── Permissions.swift          # Permission handling
│       └── LifecycleManager.swift     # App lifecycle
│
├── Features/
│   ├── Login/
│   │   ├── LoginView.swift
│   │   └── LoginViewModel.swift
│   │
│   ├── Dashboard/
│   │   ├── DashboardView.swift
│   │   ├── DashboardViewModel.swift
│   │   └── Components/
│   │       ├── SecurityStatusCard.swift
│   │       └── LanguageStatusCard.swift
│   │
│   ├── TextEditor/
│   │   ├── TextEditorView.swift
│   │   └── TextEditorViewModel.swift
│   │
│   └── Settings/
│       ├── SettingsView.swift
│       ├── SettingsViewModel.swift
│       ├── SecuritySettingsView.swift
│       └── AboutView.swift
│
└── Utilities/
    ├── AppTheme.swift                 # Design system
    └── Extensions.swift               # Common extensions
```

## 🚀 Getting Started

### Requirements
- macOS 14.0+ (Sonoma)
- Xcode 16.0+
- Swift 5.0+

### Build & Run

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/linguaguard-macos.git
   cd linguaguard-macos
   ```

2. **Open in Xcode**
   ```bash
   open "LinguaGuard for macOS.xcodeproj"
   ```

3. **Select your development team**
   - Open project settings
   - Select the target "LinguaGuard for macOS"
   - Under "Signing & Capabilities", select your team

4. **Build and Run**
   - Press `Cmd + R` or click the play button

### Demo Usage

The app includes a **mock API mode** enabled by default for demonstration:

1. **Login**: Enter any email/password to simulate login
2. **Text Editor**: Type text to see real-time language detection
3. **Auto-Correct**: Type "teh" → suggests "the"
4. **Security Status**: View in the Security tab

## 🔒 Security Features

### Keychain Storage
```swift
// Save token securely
let keychain = KeychainService.shared
try keychain.save(token, forAccount: "auth_token")

// Retrieve token
let token: AuthToken? = try keychain.retrieve(forAccount: "auth_token")
```

### Encryption
```swift
// Encrypt sensitive data
let crypto = CryptoService.shared
let encrypted = try crypto.encrypt(sensitiveData)
let decrypted = try crypto.decrypt(encrypted)
```

### Secure Storage (Recommended)
```swift
// High-level API that combines Keychain + Encryption
let storage = SecureStorage.shared
try await storage.saveToken(authToken)
let token = try await storage.getToken()
await storage.secureLogout() // Wipes all data
```

## 📦 Distribution (Notarization)

To distribute outside the Mac App Store:

### 1. Archive the App
```bash
xcodebuild archive \
  -project "LinguaGuard for macOS.xcodeproj" \
  -scheme "LinguaGuard for macOS" \
  -archivePath ~/Desktop/LinguaGuard.xcarchive
```

### 2. Export for Distribution
```bash
xcodebuild -exportArchive \
  -archivePath ~/Desktop/LinguaGuard.xcarchive \
  -exportPath ~/Desktop/LinguaGuard-Export \
  -exportOptionsPlist ExportOptions.plist
```

### 3. Notarize
```bash
xcrun notarytool submit "LinguaGuard for macOS.app" \
  --apple-id "your@email.com" \
  --team-id "TEAM_ID" \
  --password "app-specific-password" \
  --wait
```

### 4. Staple
```bash
xcrun stapler staple "LinguaGuard for macOS.app"
```

## 🧪 Testing

Run the test suite:
```bash
xcodebuild test \
  -project "LinguaGuard for macOS.xcodeproj" \
  -scheme "LinguaGuard for macOS" \
  -destination "platform=macOS"
```

### Test Coverage
- `KeychainServiceTests`: Keychain save/retrieve/delete
- `CryptoServiceTests`: Encryption roundtrip
- `LanguageDetectorTests`: Multi-language detection
- `AutoCorrectEngineTests`: Typo correction accuracy

## 🎨 Design System

The app uses a consistent design system defined in `AppTheme.swift`:

```swift
// Colors
AppTheme.Colors.primary
AppTheme.Colors.success
AppTheme.Colors.error

// Typography
AppTheme.Typography.largeTitle
AppTheme.Typography.body
AppTheme.Typography.caption

// Spacing
AppTheme.Spacing.sm  // 8pt
AppTheme.Spacing.md  // 12pt
AppTheme.Spacing.lg  // 16pt
```

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 👨‍💻 Author

**Mohamed Ahmed**  
Senior macOS/iOS Developer

---

<p align="center">
  Built with ❤️ using SwiftUI
</p>
