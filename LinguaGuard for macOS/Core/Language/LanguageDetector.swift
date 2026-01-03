//
//  LanguageDetector.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import NaturalLanguage

// MARK: - Language Detector

/// Detects the language of text using Apple's NaturalLanguage framework
final class LanguageDetector: Sendable {
    
    // MARK: - Singleton
    
    static let shared = LanguageDetector()
    
    // MARK: - Properties
    
    private let recognizer: NLLanguageRecognizer
    private let minimumConfidence: Double = 0.5
    
    // MARK: - Initialization
    
    init() {
        self.recognizer = NLLanguageRecognizer()
    }
    
    // MARK: - Public Methods
    
    /// Detect the primary language of the given text
    /// - Parameter text: The text to analyze
    /// - Returns: The detected language, or nil if unable to detect
    func detectLanguage(from text: String) -> DetectedLanguage? {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        
        // Reset and process new text
        recognizer.reset()
        recognizer.processString(text)
        
        // Get the dominant language
        guard let dominantLanguage = recognizer.dominantLanguage else {
            return nil
        }
        
        // Get hypotheses for confidence score
        let hypotheses = recognizer.languageHypotheses(withMaximum: 1)
        let confidence = hypotheses[dominantLanguage] ?? 0.0
        
        // Only return if confidence is above threshold
        guard confidence >= minimumConfidence else {
            return nil
        }
        
        return mapToDetectedLanguage(dominantLanguage, confidence: confidence)
    }
    
    /// Detect multiple possible languages with confidence scores
    /// - Parameters:
    ///   - text: The text to analyze
    ///   - maxResults: Maximum number of results to return
    /// - Returns: Array of detected languages sorted by confidence
    func detectLanguages(from text: String, maxResults: Int = 5) -> [DetectedLanguage] {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return []
        }
        
        recognizer.reset()
        recognizer.processString(text)
        
        let hypotheses = recognizer.languageHypotheses(withMaximum: maxResults)
        
        return hypotheses
            .sorted { $0.value > $1.value }
            .compactMap { language, confidence -> DetectedLanguage? in
                guard confidence >= minimumConfidence else { return nil }
                return mapToDetectedLanguage(language, confidence: confidence)
            }
    }
    
    /// Check if the text is in a specific language
    /// - Parameters:
    ///   - text: The text to check
    ///   - languageCode: ISO 639-1 language code to check for
    /// - Returns: True if the text appears to be in the specified language
    func isLanguage(_ text: String, languageCode: String) -> Bool {
        guard let detected = detectLanguage(from: text) else {
            return false
        }
        return detected.code == languageCode
    }
    
    /// Detect the script used in the text
    /// - Parameter text: The text to analyze
    /// - Returns: The detected script
    func detectScript(from text: String) -> LanguageScript {
        guard !text.isEmpty else {
            return .unknown
        }
        
        // Use Unicode scalar ranges for script detection
        for char in text {
            guard let scalar = char.unicodeScalars.first else { continue }
            let value = scalar.value
            
            // Arabic: U+0600–U+06FF
            if (0x0600...0x06FF).contains(value) {
                return .arabic
            }
            // Hebrew: U+0590–U+05FF
            else if (0x0590...0x05FF).contains(value) {
                return .hebrew
            }
            // Cyrillic: U+0400–U+04FF
            else if (0x0400...0x04FF).contains(value) {
                return .cyrillic
            }
            // CJK Unified Ideographs: U+4E00–U+9FFF
            else if (0x4E00...0x9FFF).contains(value) {
                return .hanzi
            }
            // Hiragana: U+3040–U+309F, Katakana: U+30A0–U+30FF
            else if (0x3040...0x309F).contains(value) || (0x30A0...0x30FF).contains(value) {
                return .japanese
            }
            // Hangul: U+AC00–U+D7AF
            else if (0xAC00...0xD7AF).contains(value) {
                return .hangul
            }
        }
        
        return .latin
    }
    
    /// Detect the text direction
    /// - Parameter text: The text to analyze
    /// - Returns: The text direction (LTR or RTL)
    func detectTextDirection(from text: String) -> TextDirection {
        guard let detected = detectLanguage(from: text) else {
            return .leftToRight
        }
        return detected.direction
    }
    
    // MARK: - Private Methods
    
    /// Map NLLanguage to DetectedLanguage
    private func mapToDetectedLanguage(_ language: NLLanguage, confidence: Double) -> DetectedLanguage {
        let code = language.rawValue
        
        // Find in supported languages
        if let supported = DetectedLanguage.supportedLanguages.first(where: { $0.code == code }) {
            return DetectedLanguage(
                code: supported.code,
                name: supported.name,
                nativeName: supported.nativeName,
                confidence: confidence,
                script: supported.script,
                direction: supported.direction
            )
        }
        
        // Return generic language info
        let locale = Locale(identifier: code)
        let name = locale.localizedString(forLanguageCode: code) ?? code
        
        return DetectedLanguage(
            code: code,
            name: name,
            nativeName: name,
            confidence: confidence
        )
    }
}

// MARK: - Convenience Extensions

extension String {
    /// Detect the language of this string
    var detectedLanguage: DetectedLanguage? {
        LanguageDetector.shared.detectLanguage(from: self)
    }
    
    /// Get all possible languages for this string
    var possibleLanguages: [DetectedLanguage] {
        LanguageDetector.shared.detectLanguages(from: self)
    }
    
    /// Check if this string is in Arabic
    var isArabic: Bool {
        LanguageDetector.shared.isLanguage(self, languageCode: "ar")
    }
    
    /// Check if this string is in English
    var isEnglish: Bool {
        LanguageDetector.shared.isLanguage(self, languageCode: "en")
    }
}
