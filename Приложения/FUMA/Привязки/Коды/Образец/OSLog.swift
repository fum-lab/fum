// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import OSLog

@MainActor func примерOSLog(_ числа: inout [String: String]) {
    числа["OSLog.OSLogEntry.StoreCategory.init(rawValue:Int)"] = String(OSLogEntry.StoreCategory.longTerm1.rawValue as Int)
    числа["OSLog.OSLogEntryLog.Level.init(rawValue:Int)"] = String(OSLogEntryLog.Level.debug.rawValue as Int)
    числа["OSLog.OSLogEntrySignpost.SignpostType.init(rawValue:Int)"] = String(OSLogEntrySignpost.SignpostType.event.rawValue as Int)
    числа["OSLog.OSLogEnumerator.Options.init(rawValue:UInt)"] = String(OSLogEnumerator.Options.reverse.rawValue as UInt)
    числа["OSLog.OSLogMessageComponent.ArgumentCategory.init(rawValue:Int)"] = String(OSLogMessageComponent.ArgumentCategory.data.rawValue as Int)
    числа["OSLog.OSLogStore.Scope.init(rawValue:Int)"] = String(OSLogStore.Scope.currentProcessIdentifier.rawValue as Int)
}
