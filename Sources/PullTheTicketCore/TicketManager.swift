//
//  TicketManager.swift
//  PullTheTicket
//
//  Created by Альберт Буданов on 30.06.2025.
//

import Foundation
import PullTheTicketContracts
import PullTheTicketModels
import PullTheTicketPersistence

public final class TicketManager: ObservableObject, TicketManaging {
    @Published public var tickets: [Ticket] = []
    private let storage: any KeyValueStoring
    private let ticketsKey = AppStorageKeys.tickets
    
    public init(storage: any KeyValueStoring = UserDefaults.standard) {
        self.storage = storage
        loadTickets()
    }
    
    public func saveTicket(_ ticket: Ticket) {
        tickets.append(ticket)
        saveToUserDefaults()
    }
    
    public func updateTicket(oldTicket: Ticket, newTicket: Ticket) {
        if let index = tickets.firstIndex(where: { $0.id == oldTicket.id }) {
            tickets[index] = newTicket
            saveToUserDefaults()
        }
    }
    
    public func deleteTicket(_ ticket: Ticket) {
        print("Удаляем билет: \(ticket.title) с ID: \(ticket.id)")
        print("До удаления: \(tickets.count) билетов")
        tickets.removeAll { $0.id == ticket.id }
        print("После удаления: \(tickets.count) билетов")
        saveToUserDefaults()
    }
    
    public func clearAllData() {
        print("Очищаем все данные")
        tickets = []
        storage.removeObject(forKey: ticketsKey)
    }
    
    public func loadTickets() {
        guard let data = storage.data(forKey: ticketsKey) else {
            print("Нет данных в UserDefaults для ключа: \(ticketsKey)")
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode([Ticket].self, from: data)
            tickets = decoded
            print("Успешно загружено \(tickets.count) билетов из UserDefaults")
        } catch {
            print("Ошибка при загрузке билетов: \(error)")
            tickets = []
        }
    }
    
    private func saveToUserDefaults() {
        do {
            let encoded = try JSONEncoder().encode(tickets)
            storage.set(encoded, forKey: ticketsKey)
            print("Успешно сохранено \(tickets.count) билетов в UserDefaults")
        } catch {
            print("Ошибка при сохранении билетов: \(error)")
        }
    }
} 
