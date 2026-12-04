// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreMIDI
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бda5b6578331052804fd18dc3_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.MIDINetworkSession.default()", "MIDINetworkSession", "{ MIDINetworkSession.`default`() } as @MainActor @Sendable () -> MIDINetworkSession", { MIDINetworkSession.`default`() } as @MainActor @Sendable () -> MIDINetworkSession, главныйАктор: true)
    }
}
#endif
