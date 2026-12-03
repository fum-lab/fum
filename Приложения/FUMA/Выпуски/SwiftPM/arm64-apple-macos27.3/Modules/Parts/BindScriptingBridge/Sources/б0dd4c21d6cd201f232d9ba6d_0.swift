// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreServices
import Foundation
import ScriptingBridge

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0dd4c21d6cd201f232d9ba6d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScriptingBridge.SBApplication.sendMode(SBApplication)", "CoreServices.AESendMode", "{ $0.sendMode } as @MainActor @Sendable (SBApplication) -> CoreServices.AESendMode", { $0.sendMode } as @MainActor @Sendable (SBApplication) -> CoreServices.AESendMode, зависимости: ["CoreServices"], главныйАктор: true)
        добавитьИзменение("ScriptingBridge.SBApplication.sendMode(SBApplication,CoreServices.AESendMode) set", "Void", "{ $0.sendMode = $1 } as @MainActor @Sendable (inout SBApplication, CoreServices.AESendMode) -> Void", { $0.sendMode = $1 } as @MainActor @Sendable (inout SBApplication, CoreServices.AESendMode) -> Void, зависимости: ["CoreServices"], главныйАктор: true)
    }
}
#endif
