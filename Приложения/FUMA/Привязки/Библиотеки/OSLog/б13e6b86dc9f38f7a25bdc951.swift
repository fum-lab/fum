// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import OSLog

extension КаталогAPI {
    mutating func б13e6b86dc9f38f7a25bdc951() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OSLog.OSLogStore.Scope.system()", "OSLogStore.Scope", "{ OSLogStore.Scope.system } as @Sendable () -> OSLogStore.Scope", { OSLogStore.Scope.system } as @Sendable () -> OSLogStore.Scope)
        добавить("OSLog.OSLogStore.local() throws", "OSLogStore", "{ try OSLogStore.local() } as @MainActor @Sendable () throws -> OSLogStore", { try OSLogStore.local() } as @MainActor @Sendable () throws -> OSLogStore, главныйАктор: true)
    }
}
