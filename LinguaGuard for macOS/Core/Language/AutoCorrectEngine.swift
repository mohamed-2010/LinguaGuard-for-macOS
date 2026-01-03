//
//  AutoCorrectEngine.swift
//  LinguaGuard for macOS
//
//  Created by Mohamed Ahmed on 01/05/2025.
//

import Foundation

// MARK: - Auto Correct Engine

/// Dictionary-based auto-correction engine with typo detection
final class AutoCorrectEngine: Sendable {
    
    // MARK: - Singleton
    
    static let shared = AutoCorrectEngine()
    
    // MARK: - Properties
    
    /// Common typos dictionary per language
    private let typosDictionary: [String: [String: String]]
    
    /// User-added words to ignore
    private var userDictionary: Set<String> = []
    
    // MARK: - Initialization
    
    init() {
        self.typosDictionary = Self.loadTyposDictionary()
    }
    
    // MARK: - Public Methods
    
    /// Correct text based on language
    /// - Parameters:
    ///   - text: The text to correct
    ///   - language: ISO 639-1 language code
    /// - Returns: Correction result with all corrections made
    func correctText(_ text: String, language: String = "en") -> CorrectionResult {
        guard !text.isEmpty else {
            return CorrectionResult(
                originalText: text,
                correctedText: text,
                corrections: [],
                language: language
            )
        }
        
        var correctedText = text
        var corrections: [Correction] = []
        
        // Get dictionary for language
        let dictionary = typosDictionary[language] ?? typosDictionary["en"] ?? [:]
        
        // Find and replace typos
        let words = text.components(separatedBy: .whitespacesAndNewlines)
        
        for word in words {
            let cleanWord = word.lowercased().trimmingCharacters(in: .punctuationCharacters)
            
            // Skip if in user dictionary
            guard !userDictionary.contains(cleanWord) else { continue }
            
            // Check for typo
            if let correction = dictionary[cleanWord] {
                // Find the range of the word
                if let range = correctedText.range(of: word, options: .caseInsensitive) {
                    // Preserve original capitalization
                    let correctedWord = preserveCapitalization(original: word, corrected: correction)
                    
                    corrections.append(Correction(
                        original: word,
                        corrected: correctedWord,
                        range: range,
                        type: .spelling
                    ))
                    
                    correctedText = correctedText.replacingCharacters(in: range, with: correctedWord)
                }
            }
        }
        
        return CorrectionResult(
            originalText: text,
            correctedText: correctedText,
            corrections: corrections,
            language: language
        )
    }
    
    /// Get suggestions for a word
    /// - Parameters:
    ///   - word: The word to get suggestions for
    ///   - language: ISO 639-1 language code
    ///   - maxSuggestions: Maximum number of suggestions
    /// - Returns: Array of suggested corrections
    func getSuggestions(for word: String, language: String = "en", maxSuggestions: Int = 5) -> [String] {
        let dictionary = typosDictionary[language] ?? typosDictionary["en"] ?? [:]
        let cleanWord = word.lowercased()
        
        // First check direct typo match
        if let correction = dictionary[cleanWord] {
            return [correction]
        }
        
        // Find similar words using Levenshtein distance
        var suggestions: [(String, Int)] = []
        
        for (typo, correction) in dictionary {
            let distance = levenshteinDistance(cleanWord, typo)
            if distance <= 2 { // Within 2 edits
                suggestions.append((correction, distance))
            }
        }
        
        // Sort by distance and return unique suggestions
        return Array(Set(suggestions.sorted { $0.1 < $1.1 }.prefix(maxSuggestions).map { $0.0 }))
    }
    
    /// Add a word to the user dictionary
    /// - Parameter word: The word to add
    func addToUserDictionary(_ word: String) {
        userDictionary.insert(word.lowercased())
    }
    
    /// Remove a word from the user dictionary
    /// - Parameter word: The word to remove
    func removeFromUserDictionary(_ word: String) {
        userDictionary.remove(word.lowercased())
    }
    
    /// Check if a word is in the user dictionary
    /// - Parameter word: The word to check
    /// - Returns: True if the word is in the user dictionary
    func isInUserDictionary(_ word: String) -> Bool {
        userDictionary.contains(word.lowercased())
    }
    
    // MARK: - Private Methods
    
    /// Preserve capitalization when correcting
    private func preserveCapitalization(original: String, corrected: String) -> String {
        guard !original.isEmpty, !corrected.isEmpty else {
            return corrected
        }
        
        // All uppercase
        if original == original.uppercased() {
            return corrected.uppercased()
        }
        
        // Title case (first letter uppercase)
        if original.first!.isUppercase {
            return corrected.prefix(1).uppercased() + corrected.dropFirst()
        }
        
        return corrected
    }
    
    /// Calculate Levenshtein distance between two strings
    private func levenshteinDistance(_ s1: String, _ s2: String) -> Int {
        let s1Array = Array(s1)
        let s2Array = Array(s2)
        let m = s1Array.count
        let n = s2Array.count
        
        if m == 0 { return n }
        if n == 0 { return m }
        
        var matrix = [[Int]](repeating: [Int](repeating: 0, count: n + 1), count: m + 1)
        
        for i in 0...m { matrix[i][0] = i }
        for j in 0...n { matrix[0][j] = j }
        
        for i in 1...m {
            for j in 1...n {
                let cost = s1Array[i - 1] == s2Array[j - 1] ? 0 : 1
                matrix[i][j] = min(
                    matrix[i - 1][j] + 1,      // deletion
                    matrix[i][j - 1] + 1,      // insertion
                    matrix[i - 1][j - 1] + cost // substitution
                )
            }
        }
        
        return matrix[m][n]
    }
    
    /// Load the typos dictionary
    private static func loadTyposDictionary() -> [String: [String: String]] {
        // English common typos
        let englishTypos: [String: String] = [
            // Common typos
            "teh": "the",
            "thier": "their",
            "recieve": "receive",
            "occured": "occurred",
            "seperate": "separate",
            "definately": "definitely",
            "accomodate": "accommodate",
            "occurence": "occurrence",
            "refering": "referring",
            "untill": "until",
            "begining": "beginning",
            "beleive": "believe",
            "calender": "calendar",
            "collegue": "colleague",
            "commitee": "committee",
            "concious": "conscious",
            "embarass": "embarrass",
            "enviroment": "environment",
            "goverment": "government",
            "harrass": "harass",
            "independant": "independent",
            "judgement": "judgment",
            "knowlege": "knowledge",
            "libary": "library",
            "lisence": "license",
            "mispell": "misspell",
            "neccessary": "necessary",
            "noticable": "noticeable",
            "occassion": "occasion",
            "persistant": "persistent",
            "posession": "possession",
            "prefered": "preferred",
            "privelege": "privilege",
            "recomend": "recommend",
            "relevent": "relevant",
            "rythm": "rhythm",
            "succesful": "successful",
            "suprise": "surprise",
            "tommorow": "tomorrow",
            "wierd": "weird",
            "writting": "writing",
            "youre": "you're",
            "dont": "don't",
            "cant": "can't",
            "wont": "won't",
            "im": "I'm",
            "ive": "I've",
            "hte": "the",
            "adn": "and",
            "taht": "that",
            "waht": "what"
        ]
        
        // Add more languages as needed
        let frenchTypos: [String: String] = [
            "apartament": "appartement",
            "beaucoups": "beaucoup",
            "j'ais": "j'ai",
            "sa": "ça",
            "ses": "c'est"
        ]
        
        let germanTypos: [String: String] = [
            "das": "dass",
            "unt": "und",
            "nich": "nicht"
        ]
        
        return [
            "en": englishTypos,
            "fr": frenchTypos,
            "de": germanTypos
        ]
    }
}
