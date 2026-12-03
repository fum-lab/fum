// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import DVDPlayback
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б096e491ce0a30e5f66a106e4_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DVDPlayback.DVDState.init(rawValue:Darwin.OSStatus)", "DVDState?", "{ DVDState(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> DVDState?", { DVDState(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> DVDState?, зависимости: ["Darwin"])
    }
}
#endif
