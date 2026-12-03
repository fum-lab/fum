// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreWLAN
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreWLAN() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreWLAN.CWChannelBand.rawValue(CWChannelBand)", "Int", "{ $0.rawValue } as @Sendable (CWChannelBand) -> Int", { $0.rawValue } as @Sendable (CWChannelBand) -> Int)
        добавить("CoreWLAN.CWChannelWidth.rawValue(CWChannelWidth)", "Int", "{ $0.rawValue } as @Sendable (CWChannelWidth) -> Int", { $0.rawValue } as @Sendable (CWChannelWidth) -> Int)
        добавить("CoreWLAN.CWCipherKeyFlags.rawValue(CWCipherKeyFlags)", "UInt", "{ $0.rawValue } as @Sendable (CWCipherKeyFlags) -> UInt", { $0.rawValue } as @Sendable (CWCipherKeyFlags) -> UInt)
        добавить("CoreWLAN.CWErr.rawValue(CWErr)", "Int", "{ $0.rawValue } as @Sendable (CWErr) -> Int", { $0.rawValue } as @Sendable (CWErr) -> Int)
        добавить("CoreWLAN.CWEventType.rawValue(CWEventType)", "Int", "{ $0.rawValue } as @Sendable (CWEventType) -> Int", { $0.rawValue } as @Sendable (CWEventType) -> Int)
        добавить("CoreWLAN.CWInterfaceMode.rawValue(CWInterfaceMode)", "Int", "{ $0.rawValue } as @Sendable (CWInterfaceMode) -> Int", { $0.rawValue } as @Sendable (CWInterfaceMode) -> Int)
        добавить("CoreWLAN.CWKeychainDomain.rawValue(CWKeychainDomain)", "Int", "{ $0.rawValue } as @Sendable (CWKeychainDomain) -> Int", { $0.rawValue } as @Sendable (CWKeychainDomain) -> Int)
        добавить("CoreWLAN.CWPHYMode.rawValue(CWPHYMode)", "Int", "{ $0.rawValue } as @Sendable (CWPHYMode) -> Int", { $0.rawValue } as @Sendable (CWPHYMode) -> Int)
        добавить("CoreWLAN.CWSecurity.rawValue(CWSecurity)", "Int", "{ $0.rawValue } as @Sendable (CWSecurity) -> Int", { $0.rawValue } as @Sendable (CWSecurity) -> Int)
    }
}
#endif
