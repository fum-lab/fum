// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreAudioKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б590b839d1b2d5c7e28bd438d_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudioKit.AUGenericViewController.auAudioUnit(AUGenericViewController)", "AudioToolbox.AUAudioUnit?", "{ $0.auAudioUnit } as @MainActor @Sendable (AUGenericViewController) -> AudioToolbox.AUAudioUnit?", { $0.auAudioUnit } as @MainActor @Sendable (AUGenericViewController) -> AudioToolbox.AUAudioUnit?, зависимости: ["AudioToolbox"], главныйАктор: true)
        добавитьИзменение("CoreAudioKit.AUGenericViewController.auAudioUnit(AUGenericViewController,AudioToolbox.AUAudioUnit?) set", "Void", "{ $0.auAudioUnit = $1 } as @MainActor @Sendable (inout AUGenericViewController, AudioToolbox.AUAudioUnit?) -> Void", { $0.auAudioUnit = $1 } as @MainActor @Sendable (inout AUGenericViewController, AudioToolbox.AUAudioUnit?) -> Void, зависимости: ["AudioToolbox"], главныйАктор: true)
    }
}
#endif
