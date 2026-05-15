//
//  StatisticsManager.swift
//  PullTheTicket
//
//  Created by Альберт Буданов on 30.06.2025.
//

import Foundation
import SwiftUI
import PullTheTicketContracts
import PullTheTicketModels
import PullTheTicketPersistence

public final class StatisticsManager: ObservableObject, StatisticsManaging {
    @Published public var statistics: [TestStatistics] = []
    
    private let storage: any KeyValueStoring
    private let statisticsKey = AppStorageKeys.statistics
    
    public init(storage: any KeyValueStoring = UserDefaults.standard) {
        self.storage = storage
        loadStatistics()
    }
    
    // MARK: - Data Management
    public func loadStatistics() {
        // Принудительно загружаем данные из UserDefaults
        storage.synchronize()
        
        if let data = storage.data(forKey: statisticsKey),
           let decodedStatistics = try? JSONDecoder().decode([TestStatistics].self, from: data) {
            statistics = decodedStatistics
        } else {
            statistics = []
        }
        
        // Принудительно обновляем UI
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    public func saveStatistics() {
        if let encoded = try? JSONEncoder().encode(statistics) {
            storage.set(encoded, forKey: statisticsKey)
        }
    }
    
    // MARK: - Statistics Management
    public func addTestResult(correctAnswers: Int, totalQuestions: Int, themeName: String) {
        let testResult = TestResult(correctAnswers: correctAnswers, totalQuestions: totalQuestions, themeName: themeName)
        
        if let index = statistics.firstIndex(where: { $0.themeName == themeName }) {
            statistics[index].totalTests += 1
            statistics[index].correctAnswers += correctAnswers
            statistics[index].totalQuestions += totalQuestions
            statistics[index].lastTestDate = Date()
            statistics[index].testHistory.append(testResult)
            
            if correctAnswers > statistics[index].bestScore {
                statistics[index].bestScore = correctAnswers
            }
            
            let totalScore = statistics[index].testHistory.reduce(0) { $0 + $1.correctAnswers }
            statistics[index].averageScore = Double(totalScore) / Double(statistics[index].totalTests)
        } else {
            var newStatistics = TestStatistics(themeName: themeName)
            newStatistics.totalTests = 1
            newStatistics.correctAnswers = correctAnswers
            newStatistics.totalQuestions = totalQuestions
            newStatistics.bestScore = correctAnswers
            newStatistics.averageScore = Double(correctAnswers)
            newStatistics.lastTestDate = Date()
            newStatistics.testHistory = [testResult]
            
            statistics.append(newStatistics)
        }
        
        saveStatistics()
    }
    
    public func getStatistics(for themeName: String) -> TestStatistics? {
        let result = statistics.first { $0.themeName == themeName }
        return result
    }
    
    public func getAllStatistics() -> [TestStatistics] {
        return statistics.sorted { $0.themeName < $1.themeName }
    }
    
    public func clearStatistics() {
        statistics.removeAll()
        saveStatistics()
    }
    
    public func clearStatistics(for themeName: String) {
        statistics.removeAll { $0.themeName == themeName }
        saveStatistics()
    }
    
    public func clearAllStatistics() {
        statistics.removeAll()
        saveStatistics()
    }
    
    public func clearStatisticsForAllThemes() {
        // Очищаем статистику только для пользовательских тем, оставляя "Все темы"
        statistics.removeAll { $0.themeName != "Все темы" }
        saveStatistics()
    }
    
    // MARK: - Analytics
    public func getOverallStatistics() -> (totalTests: Int, averageAccuracy: Double, totalThemes: Int) {
        let totalTests = statistics.reduce(0) { $0 + $1.totalTests }
        let totalCorrect = statistics.reduce(0) { $0 + $1.correctAnswers }
        let totalQuestions = statistics.reduce(0) { $0 + $1.totalQuestions }
        
        let averageAccuracy = totalQuestions > 0 ? Double(totalCorrect) / Double(totalQuestions) * 100.0 : 0.0
        
        return (totalTests: totalTests, averageAccuracy: averageAccuracy, totalThemes: statistics.count)
    }
    
    public func getBestPerformingTheme() -> TestStatistics? {
        return statistics.max { $0.averageScore < $1.averageScore }
    }
    
    public func getMostTestedTheme() -> TestStatistics? {
        return statistics.max { $0.totalTests < $1.totalTests }
    }
    
    public func getRecentTests(limit: Int = 10) -> [TestResult] {
        let allResults = statistics.flatMap { $0.testHistory }
        return allResults.sorted { $0.date > $1.date }.prefix(limit).map { $0 }
    }
} 
