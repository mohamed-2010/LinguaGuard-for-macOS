//
//  TextEditorViewModel.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation
import Combine

// MARK: - Text Editor View Model

@MainActor
final class TextEditorViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var text: String = ""
    @Published private(set) var processingResult: TextProcessingResult = .empty
    @Published private(set) var isProcessing: Bool = false
    @Published private(set) var detectedLanguage: DetectedLanguage?
    @Published var showCorrectionSuggestions: Bool = true
    
    // MARK: - Properties
    
    private let textProcessor: TextProcessor
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    
    var correctedText: String {
        processingResult.correctionResult?.correctedText ?? text
    }
    
    var hasCorrections: Bool {
        processingResult.correctionResult?.hasCorrections ?? false
    }
    
    var corrections: [Correction] {
        processingResult.correctionResult?.corrections ?? []
    }
    
    var processingTimeFormatted: String {
        String(format: "%.1f ms", processingResult.processingTime * 1000)
    }
    
    // MARK: - Initialization
    
    init(textProcessor: TextProcessor = .shared) {
        self.textProcessor = textProcessor
        
        // Set initial values synchronously
        self.processingResult = textProcessor.lastResult
        self.isProcessing = textProcessor.isProcessing
        self.detectedLanguage = textProcessor.currentLanguage
        
        // Defer binding setup to avoid publishing during view init
        Task { @MainActor [weak self] in
            self?.setupBindings()
        }
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // Observe text changes and trigger processing
        $text
            .dropFirst()
            .removeDuplicates()
            .sink { [weak self] newText in
                self?.textProcessor.processTextDebounced(newText)
            }
            .store(in: &cancellables)
        
        // Observe processing results
        textProcessor.$lastResult
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newResult in
                self?.processingResult = newResult
            }
            .store(in: &cancellables)
        
        // Observe processing state
        textProcessor.$isProcessing
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newValue in
                self?.isProcessing = newValue
            }
            .store(in: &cancellables)
        
        // Observe detected language
        textProcessor.$currentLanguage
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newLanguage in
                self?.detectedLanguage = newLanguage
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Actions
    
    /// Apply corrections to the text
    func applyCorrections() {
        if let corrected = processingResult.correctionResult?.correctedText {
            text = corrected
        }
    }
    
    /// Clear text
    func clearText() {
        text = ""
    }
    
    /// Add word to user dictionary
    func addToDictionary(_ word: String) {
        textProcessor.addToUserDictionary(word)
        // Reprocess to update corrections
        Task {
            await textProcessor.processText(text)
        }
    }
    
    /// Get suggestions for a word
    func getSuggestions(for word: String) -> [String] {
        textProcessor.getSuggestions(for: word)
    }
    
    /// Force process current text
    func processNow() {
        Task {
            await textProcessor.processText(text)
        }
    }
}
