//
//  LanguageModels.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - Detected Language

/// Represents a detected language with confidence
struct DetectedLanguage: Equatable, Identifiable {
    let id: String
    let code: String // ISO 639-1 code (e.g., "en", "ar")
    let name: String
    let nativeName: String
    let confidence: Double // 0.0 to 1.0
    let script: LanguageScript
    let direction: TextDirection
    
    init(
        code: String,
        name: String,
        nativeName: String,
        confidence: Double = 1.0,
        script: LanguageScript = .latin,
        direction: TextDirection = .leftToRight
    ) {
        self.id = code
        self.code = code
        self.name = name
        self.nativeName = nativeName
        self.confidence = confidence
        self.script = script
        self.direction = direction
    }
    
    /// Flag emoji for the language
    var flagEmoji: String {
        switch code {
        case "ar": return "🇸🇦"
        case "en": return "🇬🇧"
        case "fr": return "🇫🇷"
        case "de": return "🇩🇪"
        case "es": return "🇪🇸"
        case "it": return "🇮🇹"
        case "pt": return "🇵🇹"
        case "ru": return "🇷🇺"
        case "zh": return "🇨🇳"
        case "ja": return "🇯🇵"
        case "ko": return "🇰🇷"
        default: return "🌍"
        }
    }
    
    /// Common supported languages
    static let supportedLanguages: [DetectedLanguage] = [
        DetectedLanguage(code: "ar", name: "Arabic", nativeName: "العربية", script: .arabic, direction: .rightToLeft),
        DetectedLanguage(code: "en", name: "English", nativeName: "English", script: .latin),
        DetectedLanguage(code: "fr", name: "French", nativeName: "Français", script: .latin),
        DetectedLanguage(code: "de", name: "German", nativeName: "Deutsch", script: .latin),
        DetectedLanguage(code: "es", name: "Spanish", nativeName: "Español", script: .latin),
        DetectedLanguage(code: "it", name: "Italian", nativeName: "Italiano", script: .latin),
        DetectedLanguage(code: "pt", name: "Portuguese", nativeName: "Português", script: .latin),
        DetectedLanguage(code: "ru", name: "Russian", nativeName: "Русский", script: .cyrillic),
        DetectedLanguage(code: "zh", name: "Chinese", nativeName: "中文", script: .hanzi),
        DetectedLanguage(code: "ja", name: "Japanese", nativeName: "日本語", script: .japanese),
        DetectedLanguage(code: "ko", name: "Korean", nativeName: "한국어", script: .hangul)
    ]
    
    /// Unknown language
    static let unknown = DetectedLanguage(
        code: "und",
        name: "Unknown",
        nativeName: "Unknown",
        confidence: 0.0
    )
}

// MARK: - Language Script

/// Script types for different languages
enum LanguageScript: String, Codable {
    case latin = "Latin"
    case arabic = "Arabic"
    case cyrillic = "Cyrillic"
    case hanzi = "Han"
    case japanese = "Japanese"
    case hangul = "Hangul"
    case hebrew = "Hebrew"
    case devanagari = "Devanagari"
    case thai = "Thai"
    case unknown = "Unknown"
}

// MARK: - Text Direction

/// Text direction for rendering
enum TextDirection: String, Codable {
    case leftToRight = "ltr"
    case rightToLeft = "rtl"
}

// MARK: - Correction Result

/// Result of auto-correction
struct CorrectionResult: Equatable {
    let originalText: String
    let correctedText: String
    let corrections: [Correction]
    let language: String
    
    /// Whether any corrections were made
    var hasCorrections: Bool {
        !corrections.isEmpty
    }
    
    /// Number of corrections made
    var correctionCount: Int {
        corrections.count
    }
}

/// A single correction
struct Correction: Equatable, Identifiable {
    let id: UUID
    let original: String
    let corrected: String
    let range: Range<String.Index>
    let type: CorrectionType
    
    init(original: String, corrected: String, range: Range<String.Index>, type: CorrectionType = .spelling) {
        self.id = UUID()
        self.original = original
        self.corrected = corrected
        self.range = range
        self.type = type
    }
}

/// Types of corrections
enum CorrectionType: String, Codable {
    case spelling
    case grammar
    case punctuation
    case capitalization
}

// MARK: - Text Processing Result

/// Combined result of text processing
struct TextProcessingResult: Equatable {
    let detectedLanguage: DetectedLanguage?
    let correctionResult: CorrectionResult?
    let processingTime: TimeInterval
    let timestamp: Date
    
    init(
        detectedLanguage: DetectedLanguage? = nil,
        correctionResult: CorrectionResult? = nil,
        processingTime: TimeInterval = 0
    ) {
        self.detectedLanguage = detectedLanguage
        self.correctionResult = correctionResult
        self.processingTime = processingTime
        self.timestamp = Date()
    }
    
    static let empty = TextProcessingResult()
}

// MARK: - Language Preference

/// User language preferences
struct LanguagePreferences: Codable, Equatable {
    var enableAutoCorrect: Bool
    var enableLanguageDetection: Bool
    var preferredLanguage: String?
    var autoCorrectDelay: TimeInterval
    var showConfidenceScore: Bool
    
    init(
        enableAutoCorrect: Bool = true,
        enableLanguageDetection: Bool = true,
        preferredLanguage: String? = nil,
        autoCorrectDelay: TimeInterval = 0.3,
        showConfidenceScore: Bool = false
    ) {
        self.enableAutoCorrect = enableAutoCorrect
        self.enableLanguageDetection = enableLanguageDetection
        self.preferredLanguage = preferredLanguage
        self.autoCorrectDelay = autoCorrectDelay
        self.showConfidenceScore = showConfidenceScore
    }
    
    static let `default` = LanguagePreferences()
}
