import Foundation
import SwiftUI
import Combine

@MainActor
class UserData: ObservableObject {
    @Published var unlockedCategories: Set<ErrorCategory> = [] {
        didSet { saveCategories() }
    }
    @Published var completedQuizzes: Set<ErrorCategory> = [] {
        didSet { saveCompletedQuizzes() }
    }
    @Published var lastQuizTitle: String? = "Syntax Error" // Default for display
    @Published var lastQuizScore: Int? = 100 // Default for display
    @Published var unlockedBadges: Set<String> = [] {
        didSet { saveBadges() }
    }
    
    @Published var dailyStreak: Int = UserDefaults.standard.integer(forKey: "dailyStreak") {
        didSet { UserDefaults.standard.set(dailyStreak, forKey: "dailyStreak") }
    }
    
    @Published var lastSolvedDate: Double = UserDefaults.standard.double(forKey: "lastSolvedDate") {
        didSet { UserDefaults.standard.set(lastSolvedDate, forKey: "lastSolvedDate") }
    }
    
    init() {
        if let data = UserDefaults.standard.data(forKey: "unlockedCategories"),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            self.unlockedCategories = Set(decoded.compactMap { ErrorCategory(rawValue: $0) })
        }
        
        if let data = UserDefaults.standard.data(forKey: "completedQuizzes"),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            self.completedQuizzes = Set(decoded.compactMap { ErrorCategory(rawValue: $0) })
        }
        
        if let data = UserDefaults.standard.data(forKey: "unlockedBadges"),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            self.unlockedBadges = Set(decoded)
        }
        checkStreakStatus()
    }
    
    func checkStreakStatus() {
        guard lastSolvedDate != 0 else { return }
        
        let calendar = Calendar.current
        let lastDate = Date(timeIntervalSince1970: lastSolvedDate)
        
        if !calendar.isDateInToday(lastDate) && !calendar.isDateInYesterday(lastDate) {
            if dailyStreak != 0 {
                dailyStreak = 0
            }
        }
    }
    
    private func saveCategories() {
        let array = Array(unlockedCategories).map { $0.rawValue }
        if let encoded = try? JSONEncoder().encode(array) {
            UserDefaults.standard.set(encoded, forKey: "unlockedCategories")
        }
    }
    
    private func saveCompletedQuizzes() {
        let array = Array(completedQuizzes).map { $0.rawValue }
        if let encoded = try? JSONEncoder().encode(array) {
            UserDefaults.standard.set(encoded, forKey: "completedQuizzes")
        }
    }
    
    private func saveBadges() {
        let array = Array(unlockedBadges)
        if let encoded = try? JSONEncoder().encode(array) {
            UserDefaults.standard.set(encoded, forKey: "unlockedBadges")
        }
    }
    
    func unlockQuiz(for category: ErrorCategory) {
        unlockedCategories.insert(category)
    }
    
    func completeQuiz(for error: ErrorItem, score: Int) {
        completedQuizzes.insert(error.category)
        lastQuizTitle = error.title
        lastQuizScore = score
        if score == 100 { // Assuming 100 is perfect for now, adjust if needed
            unlockBadge(id: error.id)
        }
    }
    
    func completeQuiz(for error: ErrorItem) {
        completedQuizzes.insert(error.category)
        unlockBadge(id: error.id)
    }
    
    func unlockBadge(id: String) {
        unlockedBadges.insert(id)
    }
    
    func isCategoryFullyCompleted(for category: ErrorCategory) -> Bool {
        let categoryErrors = ErrorData.allErrors.filter { $0.category == category }
        guard !categoryErrors.isEmpty else { return false }
        
        for error in categoryErrors {
            if !unlockedBadges.contains(error.id) {
                return false
            }
        }
        return true
    }
    
    func isQuizUnlocked(for category: ErrorCategory) -> Bool {
        return unlockedCategories.contains(category)
    }
    
    func hasCompletedQuiz(for category: ErrorCategory) -> Bool {
        return completedQuizzes.contains(category)
    }
    
    func recordDailyQuizSolved() {
        let calendar = Calendar.current
        let now = Date()
        
        if lastSolvedDate == 0 {
            // First time ever solved
            dailyStreak = 1
        } else {
            let lastDate = Date(timeIntervalSince1970: lastSolvedDate)
            
            if calendar.isDateInToday(lastDate) {
                // Already solved today, do nothing to the streak, just update time
            } else if calendar.isDateInYesterday(lastDate) {
                // Streak continues!
                dailyStreak += 1
            } else {
                // Streak broken, reset to 1
                dailyStreak = 1
            }
        }
        
        lastSolvedDate = now.timeIntervalSince1970
    }
}

