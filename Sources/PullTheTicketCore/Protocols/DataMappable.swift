//
//  File.swift
//  PullTheTicketCore
//
//  Created by Кирилл Архипов on 25.05.2026.
//

import Foundation
import CoreData

public protocol DataMappable {
    associatedtype DataModel: NSManagedObject
    static var fetchRequest: NSFetchRequest<DataModel> { get }
    init(model: DataModel)
    @discardableResult
    mutating func mapToDataModel(usingContext context: NSManagedObjectContext) -> DataModel
}
