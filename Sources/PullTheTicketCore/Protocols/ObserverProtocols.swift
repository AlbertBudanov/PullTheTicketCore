//
//  File.swift
//  PullTheTicketCore
//
//  Created by Кирилл Архипов on 25.05.2026.
//

import Foundation

public protocol AppEventObserver: AnyObject {
    func eventWillStart(userInfo: [AnyHashable: Any]?)
    func eventDidFinish(userInfo: [AnyHashable: Any]?)
}

public extension AppEventObserver {
    func eventWillStart(userInfo: [AnyHashable: Any]?) {}
}
