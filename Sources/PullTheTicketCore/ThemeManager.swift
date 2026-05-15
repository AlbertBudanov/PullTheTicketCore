//
//  ThemeManager.swift
//  PullTheTicket
//
//  Created by Альберт Буданов on 30.06.2025.
//

import Foundation
import SwiftUI
import PullTheTicketContracts
import PullTheTicketModels
import PullTheTicketPersistence

public final class ThemeManager: ObservableObject, ThemeManaging {
    @Published public var themes: [Theme] = []
    @AppStorage(AppStorageKeys.isDarkMode) public var isDarkMode: Bool = false
    private let storage: any KeyValueStoring
    private let themesKey = AppStorageKeys.themes
    
    public init(storage: any KeyValueStoring = UserDefaults.standard) {
        self.storage = storage
        loadThemes()
        if themes.isEmpty {
            createDefaultThemes()
        }
    }
    
    public func toggleTheme() {
        isDarkMode.toggle()
    }
    
    public func saveTheme(_ theme: Theme) {
        themes.append(theme)
        saveToUserDefaults()
    }
    
    public func updateTheme(oldTheme: Theme, newTheme: Theme) {
        if let index = themes.firstIndex(where: { $0.id == oldTheme.id }) {
            themes[index] = newTheme
            saveToUserDefaults()
        }
    }
    
    public func deleteTheme(_ theme: Theme, ticketManager: (any TicketManaging)? = nil) {
        // Удаляем тему
        themes.removeAll { $0.id == theme.id }
        saveToUserDefaults()
        
        // Удаляем все билеты, связанные с этой темой
        if let ticketManager = ticketManager {
            let ticketsToDelete = ticketManager.tickets.filter { $0.theme == theme.name }
            for ticket in ticketsToDelete {
                ticketManager.deleteTicket(ticket)
            }
            print("Удалено \(ticketsToDelete.count) билетов для темы '\(theme.name)'")
        }
    }
    
    public func loadThemes() {
        // Принудительно загружаем данные из UserDefaults
        storage.synchronize()
        
        guard let data = storage.data(forKey: themesKey) else {
            print("Нет данных тем в UserDefaults для ключа: \(themesKey)")
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode([Theme].self, from: data)
            themes = decoded
            print("Успешно загружено \(themes.count) тем из UserDefaults")
        } catch {
            print("Ошибка при загрузке тем: \(error)")
            themes = []
        }
        
        // Принудительно обновляем UI
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    private func saveToUserDefaults() {
        do {
            let encoded = try JSONEncoder().encode(themes)
            storage.set(encoded, forKey: themesKey)
            print("Успешно сохранено \(themes.count) тем в UserDefaults")
        } catch {
            print("Ошибка при сохранении тем: \(error)")
        }
    }
    
    private func createDefaultThemes() {
        let defaultThemes = [
            Theme(name: "Программирование", color: "#007AFF"),
            Theme(name: "Математика", color: "#FF3B30"),
            Theme(name: "История", color: "#34C759"),
            Theme(name: "Литература", color: "#FF9500"),
            Theme(name: "Физика", color: "#AF52DE"),
            Theme(name: "Химия", color: "#FF2D92")
        ]
        
        themes = defaultThemes
        saveToUserDefaults()
        print("Созданы темы по умолчанию")
    }
    
    public func getThemeByName(_ name: String) -> Theme? {
        return themes.first { $0.name == name }
    }
    
    public func clearAllThemes() {
        print("Очищаем все темы")
        themes = []
        storage.removeObject(forKey: themesKey)
    }
} 
