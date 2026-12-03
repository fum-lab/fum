// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import OSLog

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б13e6b86dc9f38f7a25bdc951_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OSLog.OSLogStore.Scope.system()", "OSLogStore.Scope", "{ OSLogStore.Scope.system } as @Sendable () -> OSLogStore.Scope", { OSLogStore.Scope.system } as @Sendable () -> OSLogStore.Scope)
        добавить("OSLog.OSLogStore.local() throws", "OSLogStore", "{ try OSLogStore.local() } as @MainActor @Sendable () throws -> OSLogStore", { try OSLogStore.local() } as @MainActor @Sendable () throws -> OSLogStore, главныйАктор: true)
    }
}
#endif
