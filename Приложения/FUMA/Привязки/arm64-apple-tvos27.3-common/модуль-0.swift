// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import TVServices

extension КаталогAPI {
    mutating func модуль0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("TVServices.TVTopShelfItem.expirationDate(TVTopShelfItem)", "Foundation.Date?", "{ $0.expirationDate } as @MainActor @Sendable (TVTopShelfItem) -> Foundation.Date?", { $0.expirationDate } as @MainActor @Sendable (TVTopShelfItem) -> Foundation.Date?, главныйАктор: true)
        добавитьИзменение("TVServices.TVTopShelfItem.expirationDate(TVTopShelfItem,Foundation.Date?) set", "Void", "{ $0.expirationDate = $1 } as @MainActor @Sendable (inout TVTopShelfItem, Foundation.Date?) -> Void", { $0.expirationDate = $1 } as @MainActor @Sendable (inout TVTopShelfItem, Foundation.Date?) -> Void, главныйАктор: true)
        добавить("TVServices.TVTopShelfItem.identifier(TVTopShelfItem)", "String", "{ $0.identifier } as @MainActor @Sendable (TVTopShelfItem) -> String", { $0.identifier } as @MainActor @Sendable (TVTopShelfItem) -> String, главныйАктор: true)
        добавить("TVServices.TVTopShelfItem.init(identifier:String)", "TVTopShelfItem", "{ TVTopShelfItem(identifier: $0) } as @MainActor @Sendable (String) -> TVTopShelfItem", { TVTopShelfItem(identifier: $0) } as @MainActor @Sendable (String) -> TVTopShelfItem, главныйАктор: true)
        добавить("TVServices.TVTopShelfNamedAttribute.init(name:String,values:[String])", "TVTopShelfNamedAttribute", "{ TVTopShelfNamedAttribute(name: $0, values: $1) } as @MainActor @Sendable (String, [String]) -> TVTopShelfNamedAttribute", { TVTopShelfNamedAttribute(name: $0, values: $1) } as @MainActor @Sendable (String, [String]) -> TVTopShelfNamedAttribute, главныйАктор: true)
        добавить("TVServices.TVTopShelfNamedAttribute.name(TVTopShelfNamedAttribute)", "String", "{ $0.name } as @MainActor @Sendable (TVTopShelfNamedAttribute) -> String", { $0.name } as @MainActor @Sendable (TVTopShelfNamedAttribute) -> String, главныйАктор: true)
        добавить("TVServices.TVTopShelfNamedAttribute.values(TVTopShelfNamedAttribute)", "[String]", "{ $0.values } as @MainActor @Sendable (TVTopShelfNamedAttribute) -> [String]", { $0.values } as @MainActor @Sendable (TVTopShelfNamedAttribute) -> [String], главныйАктор: true)
    }
}
