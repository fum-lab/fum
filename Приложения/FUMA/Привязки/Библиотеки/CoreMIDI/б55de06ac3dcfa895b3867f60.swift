// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreMIDI
import Foundation

extension КаталогAPI {
    mutating func б55de06ac3dcfa895b3867f60() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreMIDI.MIDICIProfile.init(coder:Foundation.NSCoder)", "MIDICIProfile?", "{ MIDICIProfile(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> MIDICIProfile?", { MIDICIProfile(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> MIDICIProfile?, главныйАктор: true)
        добавить("CoreMIDI.MIDICIProfileState.init(coder:Foundation.NSCoder)", "MIDICIProfileState?", "{ MIDICIProfileState(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> MIDICIProfileState?", { MIDICIProfileState(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> MIDICIProfileState?, главныйАктор: true)
        добавить("CoreMIDI.MIDINetworkSession.default()", "MIDINetworkSession", "{ MIDINetworkSession.default() } as @MainActor @Sendable () -> MIDINetworkSession", { MIDINetworkSession.default() } as @MainActor @Sendable () -> MIDINetworkSession, главныйАктор: true)
    }
}
