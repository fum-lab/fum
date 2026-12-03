// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreData
import Foundation
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb7339ee1583f31919484a0e9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SwiftUI.EnvironmentValues.managedObjectContext(SwiftUI.EnvironmentValues)", "CoreData.NSManagedObjectContext", "{ $0.managedObjectContext } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> CoreData.NSManagedObjectContext", { $0.managedObjectContext } as @MainActor @Sendable (SwiftUI.EnvironmentValues) -> CoreData.NSManagedObjectContext, зависимости: ["CoreData"], главныйАктор: true)
        добавитьИзменение("SwiftUI.EnvironmentValues.managedObjectContext(SwiftUI.EnvironmentValues,CoreData.NSManagedObjectContext) set", "Void", "{ $0.managedObjectContext = $1 } as @MainActor @Sendable (inout SwiftUI.EnvironmentValues, CoreData.NSManagedObjectContext) -> Void", { $0.managedObjectContext = $1 } as @MainActor @Sendable (inout SwiftUI.EnvironmentValues, CoreData.NSManagedObjectContext) -> Void, зависимости: ["CoreData"], главныйАктор: true)
    }
}
#endif
