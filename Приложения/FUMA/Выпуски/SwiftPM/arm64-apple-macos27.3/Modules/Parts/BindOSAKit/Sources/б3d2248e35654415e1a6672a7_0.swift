// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import OSAKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3d2248e35654415e1a6672a7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("OSAKit.OSAScriptController.resultView(OSAScriptController)", "AppKit.NSTextView?", "{ $0.resultView } as @MainActor @Sendable (OSAScriptController) -> AppKit.NSTextView?", { $0.resultView } as @MainActor @Sendable (OSAScriptController) -> AppKit.NSTextView?, зависимости: ["AppKit"], главныйАктор: true)
        добавитьИзменение("OSAKit.OSAScriptController.resultView(OSAScriptController,AppKit.NSTextView?) set", "Void", "{ $0.resultView = $1 } as @MainActor @Sendable (inout OSAScriptController, AppKit.NSTextView?) -> Void", { $0.resultView = $1 } as @MainActor @Sendable (inout OSAScriptController, AppKit.NSTextView?) -> Void, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
