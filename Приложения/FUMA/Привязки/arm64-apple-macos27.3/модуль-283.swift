// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreServices
import Foundation

extension КаталогAPI {
    mutating func модуль283() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NSAppleEventDescriptor.returnID(NSAppleEventDescriptor)", "CoreServices.AEReturnID", "{ $0.returnID } as @MainActor @Sendable (NSAppleEventDescriptor) -> CoreServices.AEReturnID", { $0.returnID } as @MainActor @Sendable (NSAppleEventDescriptor) -> CoreServices.AEReturnID, зависимости: ["CoreServices"], главныйАктор: true)
        добавить("Foundation.NSAppleEventDescriptor.transactionID(NSAppleEventDescriptor)", "CoreServices.AETransactionID", "{ $0.transactionID } as @MainActor @Sendable (NSAppleEventDescriptor) -> CoreServices.AETransactionID", { $0.transactionID } as @MainActor @Sendable (NSAppleEventDescriptor) -> CoreServices.AETransactionID, зависимости: ["CoreServices"], главныйАктор: true)
    }
}
