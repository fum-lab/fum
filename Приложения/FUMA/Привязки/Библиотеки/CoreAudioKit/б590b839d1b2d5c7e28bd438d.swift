// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AudioToolbox
import CoreAudioKit
import Foundation

extension КаталогAPI {
    mutating func б590b839d1b2d5c7e28bd438d() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudioKit.AUGenericViewController.auAudioUnit(AUGenericViewController)", "AudioToolbox.AUAudioUnit?", "{ $0.auAudioUnit } as @MainActor @Sendable (AUGenericViewController) -> AudioToolbox.AUAudioUnit?", { $0.auAudioUnit } as @MainActor @Sendable (AUGenericViewController) -> AudioToolbox.AUAudioUnit?, зависимости: ["AudioToolbox"], главныйАктор: true)
        добавитьИзменение("CoreAudioKit.AUGenericViewController.auAudioUnit(AUGenericViewController,AudioToolbox.AUAudioUnit?) set", "Void", "{ $0.auAudioUnit = $1 } as @MainActor @Sendable (inout AUGenericViewController, AudioToolbox.AUAudioUnit?) -> Void", { $0.auAudioUnit = $1 } as @MainActor @Sendable (inout AUGenericViewController, AudioToolbox.AUAudioUnit?) -> Void, зависимости: ["AudioToolbox"], главныйАктор: true)
        добавить("CoreAudioKit.AUGenericViewInternal.auAudioUnit(AUGenericViewInternal)", "AudioToolbox.AUAudioUnit?", "{ $0.auAudioUnit } as @MainActor @Sendable (AUGenericViewInternal) -> AudioToolbox.AUAudioUnit?", { $0.auAudioUnit } as @MainActor @Sendable (AUGenericViewInternal) -> AudioToolbox.AUAudioUnit?, зависимости: ["AudioToolbox"], главныйАктор: true)
        добавитьИзменение("CoreAudioKit.AUGenericViewInternal.auAudioUnit(AUGenericViewInternal,AudioToolbox.AUAudioUnit?) set", "Void", "{ $0.auAudioUnit = $1 } as @MainActor @Sendable (inout AUGenericViewInternal, AudioToolbox.AUAudioUnit?) -> Void", { $0.auAudioUnit = $1 } as @MainActor @Sendable (inout AUGenericViewInternal, AudioToolbox.AUAudioUnit?) -> Void, зависимости: ["AudioToolbox"], главныйАктор: true)
    }
}
