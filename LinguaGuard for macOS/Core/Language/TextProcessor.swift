//
//  TextProcessor.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Combine

// MARK: - Text Processor

/// Background text processing pipeline with debouncing
@MainActor
final class TextProcessor: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = TextProcessor()
    
    // MARK: - Published Properties
    
    @Published private(set) var lastResult: TextProcessingResult = .empty
    @Published private(set) var isProcessing: Bool = false
    @Published private(set) var currentLanguage: DetectedLanguage?
    
    // MARK: - Properties
    
    private let languageDetector: LanguageDetector
    private let autoCorrectEngine: AutoCorrectEngine
    private var preferences: LanguagePreferences = .default
    
    private var processingTask: Task<Void, Never>?
    private var debounceTask: Task<Void, Never>?
    
    // MARK: - Initialization
    
    init(
        languageDetector: LanguageDetector = .shared,
        autoCorrectEngine: AutoCorrectEngine = .shared
    ) {
        self.languageDetector = languageDetector
        self.autoCorrectEngine = autoCorrectEngine
    }
    
    // MARK: - Public Methods
    
    /// Process text with debouncing
    /// - Parameters:
    ///   - text: The text to process
    ///   - delay: Debounce delay in seconds (default from preferences)
    func processTextDebounced(_ text: String, delay: TimeInterval? = nil) {
        // Cancel any pending debounce
        debounceTask?.cancel()
        
        let debounceDelay = delay ?? preferences.autoCorrectDelay
        
        debounceTask = Task {
            try? await Task.sleep(nanoseconds: UInt64(debounceDelay * 1_000_000_000))
            
            guard !Task.isCancelled else { return }
            
            await processText(text)
        }
    }
    
    /// Process text immediately
    /// - Parameter text: The text to process
    /// - Returns: The processing result
    @discardableResult
    func processText(_ text: String) async -> TextProcessingResult {
        // Cancel any previous processing
        processingTask?.cancel()
        
        isProcessing = true
        let startTime = Date()
        
        defer {
            isProcessing = false
        }
        
        // Empty text handling
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            let result = TextProcessingResult.empty
            lastResult = result
            currentLanguage = nil
            return result
        }
        
        return await withCheckedContinuation { continuation in
            processingTask = Task.detached { [weak self] in
                guard let self else {
                    await MainActor.run {
                        continuation.resume(returning: .empty)
                    }
                    return
                }
                
                // Step 1: Detect language
                var detectedLanguage: DetectedLanguage? = nil
                if await self.preferences.enableLanguageDetection {
                    detectedLanguage = self.languageDetector.detectLanguage(from: text)
                }
                
                // Step 2: Auto-correct
                var correctionResult: CorrectionResult? = nil
                if await self.preferences.enableAutoCorrect {
                    let languageCode = detectedLanguage?.code ?? "en"
                    correctionResult = self.autoCorrectEngine.correctText(text, language: languageCode)
                }
                
                // Calculate processing time
                let processingTime = Date().timeIntervalSince(startTime)
                
                let result = TextProcessingResult(
                    detectedLanguage: detectedLanguage,
                    correctionResult: correctionResult,
                    processingTime: processingTime
                )
                
                await MainActor.run { [weak self] in
                    self?.lastResult = result
                    self?.currentLanguage = detectedLanguage
                    continuation.resume(returning: result)
                }
            }
        }
    }
    
    /// Detect language only (without correction)
    /// - Parameter text: The text to analyze
    /// - Returns: The detected language
    func detectLanguage(_ text: String) -> DetectedLanguage? {
        languageDetector.detectLanguage(from: text)
    }
    
    /// Correct text only (without language detection)
    /// - Parameters:
    ///   - text: The text to correct
    ///   - language: Language code (defaults to current detected language)
    /// - Returns: The correction result
    func correctText(_ text: String, language: String? = nil) -> CorrectionResult {
        let languageCode = language ?? currentLanguage?.code ?? "en"
        return autoCorrectEngine.correctText(text, language: languageCode)
    }
    
    /// Get suggestions for a word
    /// - Parameters:
    ///   - word: The word to get suggestions for
    ///   - language: Language code (defaults to current detected language)
    /// - Returns: Array of suggestions
    func getSuggestions(for word: String, language: String? = nil) -> [String] {
        let languageCode = language ?? currentLanguage?.code ?? "en"
        return autoCorrectEngine.getSuggestions(for: word, language: languageCode)
    }
    
    /// Update processing preferences
    /// - Parameter preferences: New preferences
    func updatePreferences(_ preferences: LanguagePreferences) {
        self.preferences = preferences
    }
    
    /// Cancel any pending processing
    func cancelProcessing() {
        debounceTask?.cancel()
        processingTask?.cancel()
        isProcessing = false
    }
    
    /// Add a word to the user dictionary
    func addToUserDictionary(_ word: String) {
        autoCorrectEngine.addToUserDictionary(word)
    }
    
    /// Remove a word from the user dictionary
    func removeFromUserDictionary(_ word: String) {
        autoCorrectEngine.removeFromUserDictionary(word)
    }
}

// MARK: - Processing Stats

extension TextProcessor {
    
    /// Get processing statistics
    var stats: ProcessingStats {
        ProcessingStats(
            lastProcessingTime: lastResult.processingTime,
            currentLanguage: currentLanguage?.code,
            totalCorrections: lastResult.correctionResult?.correctionCount ?? 0,
            isProcessing: isProcessing
        )
    }
}

/// Processing statistics
struct ProcessingStats {
    let lastProcessingTime: TimeInterval
    let currentLanguage: String?
    let totalCorrections: Int
    let isProcessing: Bool
    
    var formattedProcessingTime: String {
        String(format: "%.1f ms", lastProcessingTime * 1000)
    }
}
