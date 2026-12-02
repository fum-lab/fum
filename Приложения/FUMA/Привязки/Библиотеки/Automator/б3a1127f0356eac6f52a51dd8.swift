// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Automator
import Foundation
import OSAKit

extension КаталогAPI {
    mutating func б3a1127f0356eac6f52a51dd8() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Automator.AMAppleScriptAction.script(AMAppleScriptAction)", "OSAKit.OSAScript?", "{ $0.script } as @MainActor @Sendable (AMAppleScriptAction) -> OSAKit.OSAScript?", { $0.script } as @MainActor @Sendable (AMAppleScriptAction) -> OSAKit.OSAScript?, зависимости: ["OSAKit"], главныйАктор: true)
        добавитьИзменение("Automator.AMAppleScriptAction.script(AMAppleScriptAction,OSAKit.OSAScript?) set", "Void", "{ $0.script = $1 } as @MainActor @Sendable (inout AMAppleScriptAction, OSAKit.OSAScript?) -> Void", { $0.script = $1 } as @MainActor @Sendable (inout AMAppleScriptAction, OSAKit.OSAScript?) -> Void, зависимости: ["OSAKit"], главныйАктор: true)
    }
}
