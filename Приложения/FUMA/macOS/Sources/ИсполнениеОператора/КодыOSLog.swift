// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import OSLog

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыOSLog() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("OSLog.OSLogEntry.StoreCategory.rawValue(OSLogEntry.StoreCategory)", "Int", "{ $0.rawValue } as @Sendable (OSLogEntry.StoreCategory) -> Int", { $0.rawValue } as @Sendable (OSLogEntry.StoreCategory) -> Int)
        добавить("OSLog.OSLogEntryLog.Level.rawValue(OSLogEntryLog.Level)", "Int", "{ $0.rawValue } as @Sendable (OSLogEntryLog.Level) -> Int", { $0.rawValue } as @Sendable (OSLogEntryLog.Level) -> Int)
        добавить("OSLog.OSLogEntrySignpost.SignpostType.rawValue(OSLogEntrySignpost.SignpostType)", "Int", "{ $0.rawValue } as @Sendable (OSLogEntrySignpost.SignpostType) -> Int", { $0.rawValue } as @Sendable (OSLogEntrySignpost.SignpostType) -> Int)
        добавить("OSLog.OSLogEnumerator.Options.rawValue(OSLogEnumerator.Options)", "UInt", "{ $0.rawValue } as @Sendable (OSLogEnumerator.Options) -> UInt", { $0.rawValue } as @Sendable (OSLogEnumerator.Options) -> UInt)
        добавить("OSLog.OSLogMessageComponent.ArgumentCategory.rawValue(OSLogMessageComponent.ArgumentCategory)", "Int", "{ $0.rawValue } as @Sendable (OSLogMessageComponent.ArgumentCategory) -> Int", { $0.rawValue } as @Sendable (OSLogMessageComponent.ArgumentCategory) -> Int)
        добавить("OSLog.OSLogStore.Scope.rawValue(OSLogStore.Scope)", "Int", "{ $0.rawValue } as @Sendable (OSLogStore.Scope) -> Int", { $0.rawValue } as @Sendable (OSLogStore.Scope) -> Int)
    }
}
#endif
