// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Automator
import Foundation
import OSAKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3a1127f0356eac6f52a51dd8_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Automator.AMAppleScriptAction.script(AMAppleScriptAction)", "OSAKit.OSAScript?", "{ $0.script } as @MainActor @Sendable (AMAppleScriptAction) -> OSAKit.OSAScript?", { $0.script } as @MainActor @Sendable (AMAppleScriptAction) -> OSAKit.OSAScript?, зависимости: ["OSAKit"], главныйАктор: true)
        добавитьИзменение("Automator.AMAppleScriptAction.script(AMAppleScriptAction,OSAKit.OSAScript?) set", "Void", "{ $0.script = $1 } as @MainActor @Sendable (inout AMAppleScriptAction, OSAKit.OSAScript?) -> Void", { $0.script = $1 } as @MainActor @Sendable (inout AMAppleScriptAction, OSAKit.OSAScript?) -> Void, зависимости: ["OSAKit"], главныйАктор: true)
    }
}
#endif
