//
//  File.swift
//  PullTheTicketCore
//
//  Created by Кирилл Архипов on 25.05.2026.
//

import Foundation

public protocol SharedServiceLogic {
    func run()
}

public protocol SharedProvider {
    func provide() -> String
}

public protocol SharedObserver: AnyObject {
    func sharedDidUpdate(value: Int)
    func sharedDidFail(error: Error)
}

public extension SharedObserver {
    func sharedDidFail(error: Error) {}
}
