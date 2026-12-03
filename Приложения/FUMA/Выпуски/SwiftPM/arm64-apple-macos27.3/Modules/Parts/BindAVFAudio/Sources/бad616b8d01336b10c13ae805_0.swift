// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import AppKit
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бad616b8d01336b10c13ae805_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioUnitComponent.icon(AVAudioUnitComponent)", "AppKit.NSImage?", "{ $0.icon } as @MainActor @Sendable (AVAudioUnitComponent) -> AppKit.NSImage?", { $0.icon } as @MainActor @Sendable (AVAudioUnitComponent) -> AppKit.NSImage?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
