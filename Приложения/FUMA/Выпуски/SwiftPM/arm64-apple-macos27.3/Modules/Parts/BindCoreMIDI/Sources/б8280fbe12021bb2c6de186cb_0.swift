// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import CoreMIDI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б8280fbe12021bb2c6de186cb_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.kMIDIDriverPropertyUsesSerial() get", "CoreFoundation.CFString", "{ CoreMIDI.kMIDIDriverPropertyUsesSerial } as @MainActor @Sendable () -> CoreFoundation.CFString", { CoreMIDI.kMIDIDriverPropertyUsesSerial } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
