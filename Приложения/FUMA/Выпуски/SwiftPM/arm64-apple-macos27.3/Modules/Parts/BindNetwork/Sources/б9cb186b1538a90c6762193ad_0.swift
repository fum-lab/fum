// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import Network

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б9cb186b1538a90c6762193ad_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Network.NWError.tls(Darwin.OSStatus)", "NWError", "{ NWError.tls($0) } as @Sendable (Darwin.OSStatus) -> NWError", { NWError.tls($0) } as @Sendable (Darwin.OSStatus) -> NWError, зависимости: ["Darwin"])
    }
}
#endif
