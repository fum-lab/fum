// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import OSLog
import os

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6366c77da7a2d975eb6f0629_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OSLog.OSLogEntrySignpost.signpostIdentifier(OSLogEntrySignpost)", "os.os_signpost_id_t", "{ $0.signpostIdentifier } as @MainActor @Sendable (OSLogEntrySignpost) -> os.os_signpost_id_t", { $0.signpostIdentifier } as @MainActor @Sendable (OSLogEntrySignpost) -> os.os_signpost_id_t, зависимости: ["os"], главныйАктор: true)
    }
}
#endif
