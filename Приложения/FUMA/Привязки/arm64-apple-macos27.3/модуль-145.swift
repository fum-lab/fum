// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import AudioToolbox
import CoreAudioKit
import Foundation

extension КаталогAPI {
    mutating func модуль145() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("CoreAudioKit.AUAudioUnit.requestViewController(AudioToolbox.AUAudioUnit) async", "AppKit.NSViewController?", "{ await $0.requestViewController() } as @MainActor @Sendable (AudioToolbox.AUAudioUnit) async -> AppKit.NSViewController?", { await $0.requestViewController() } as @MainActor @Sendable (AudioToolbox.AUAudioUnit) async -> AppKit.NSViewController?, зависимости: ["AppKit", "AudioToolbox"], главныйАктор: true)
    }
}
