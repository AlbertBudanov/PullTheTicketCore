//
//  OnboardingManager.swift
//  PullTheTicket
//
//  Created by Альберт Буданов on 30.06.2025.
//

import Foundation
import PullTheTicketContracts
import PullTheTicketPersistence

public final class OnboardingManager: ObservableObject, OnboardingManaging {
    @Published public var isFirstLaunch: Bool {
        didSet {
            storage.set(!isFirstLaunch, forKey: AppStorageKeys.hasSeenOnboarding)
        }
    }

    private let storage: any KeyValueStoring
    
    public init(storage: any KeyValueStoring = UserDefaults.standard) {
        self.storage = storage
        // Проверяем, видел ли пользователь онбординг
        let hasSeenOnboarding = storage.bool(forKey: AppStorageKeys.hasSeenOnboarding)
        self.isFirstLaunch = !hasSeenOnboarding
    }
    
    public func markOnboardingAsCompleted() {
        isFirstLaunch = false
    }
    
    public func resetOnboarding() {
        storage.removeObject(forKey: AppStorageKeys.hasSeenOnboarding)
        isFirstLaunch = true
    }
} 
