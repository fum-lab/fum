// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DVDPlayback
import Darwin
import Foundation

extension КаталогAPI {
    mutating func б096e491ce0a30e5f66a106e4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DVDPlayback.DVDState.init(rawValue:Darwin.OSStatus)", "DVDState?", "{ DVDState(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> DVDState?", { DVDState(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> DVDState?, зависимости: ["Darwin"])
    }
}
