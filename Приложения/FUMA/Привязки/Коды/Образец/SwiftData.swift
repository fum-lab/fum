// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SwiftData

@MainActor func примерSwiftData(_ значения: inout [String: String]) {
    значения["SwiftData.ModelContext.NotificationKey.init(rawValue:String)"] = String(ModelContext.NotificationKey.deletedIdentifiers.rawValue as String)
    значения["SwiftData.Schema.Relationship.DeleteRule.init(rawValue:String)"] = String(Schema.Relationship.DeleteRule.cascade.rawValue as String)
}
