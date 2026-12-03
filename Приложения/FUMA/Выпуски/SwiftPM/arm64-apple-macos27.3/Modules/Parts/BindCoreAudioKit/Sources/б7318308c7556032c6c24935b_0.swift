// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import AudioToolbox
import CoreAudioKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б7318308c7556032c6c24935b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("CoreAudioKit.AUAudioUnit.requestViewController(AudioToolbox.AUAudioUnit) async", "AppKit.NSViewController?", "{ await $0.requestViewController() } as @MainActor @Sendable (AudioToolbox.AUAudioUnit) async -> AppKit.NSViewController?", { await $0.requestViewController() } as @MainActor @Sendable (AudioToolbox.AUAudioUnit) async -> AppKit.NSViewController?, зависимости: ["AppKit", "AudioToolbox"], главныйАктор: true)
    }
}
#endif
