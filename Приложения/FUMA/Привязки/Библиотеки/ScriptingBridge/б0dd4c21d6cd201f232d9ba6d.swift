// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreServices
import Foundation
import ScriptingBridge

extension КаталогAPI {
    mutating func б0dd4c21d6cd201f232d9ba6d() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScriptingBridge.SBApplication.sendMode(SBApplication)", "CoreServices.AESendMode", "{ $0.sendMode } as @MainActor @Sendable (SBApplication) -> CoreServices.AESendMode", { $0.sendMode } as @MainActor @Sendable (SBApplication) -> CoreServices.AESendMode, зависимости: ["CoreServices"], главныйАктор: true)
        добавитьИзменение("ScriptingBridge.SBApplication.sendMode(SBApplication,CoreServices.AESendMode) set", "Void", "{ $0.sendMode = $1 } as @MainActor @Sendable (inout SBApplication, CoreServices.AESendMode) -> Void", { $0.sendMode = $1 } as @MainActor @Sendable (inout SBApplication, CoreServices.AESendMode) -> Void, зависимости: ["CoreServices"], главныйАктор: true)
    }
}
