// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import DVDPlayback
import Darwin
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыDVDPlayback() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("DVDPlayback.DVDAspectRatio.rawValue(DVDAspectRatio)", "Int16", "{ $0.rawValue } as @Sendable (DVDAspectRatio) -> Int16", { $0.rawValue } as @Sendable (DVDAspectRatio) -> Int16)
        добавить("DVDPlayback.DVDAudioFormat.rawValue(DVDAudioFormat)", "Int16", "{ $0.rawValue } as @Sendable (DVDAudioFormat) -> Int16", { $0.rawValue } as @Sendable (DVDAudioFormat) -> Int16)
        добавить("DVDPlayback.DVDDomainCode.rawValue(DVDDomainCode)", "UInt32", "{ $0.rawValue } as @Sendable (DVDDomainCode) -> UInt32", { $0.rawValue } as @Sendable (DVDDomainCode) -> UInt32)
        добавить("DVDPlayback.DVDEventCode.rawValue(DVDEventCode)", "UInt32", "{ $0.rawValue } as @Sendable (DVDEventCode) -> UInt32", { $0.rawValue } as @Sendable (DVDEventCode) -> UInt32)
        добавить("DVDPlayback.DVDFormat.rawValue(DVDFormat)", "Int16", "{ $0.rawValue } as @Sendable (DVDFormat) -> Int16", { $0.rawValue } as @Sendable (DVDFormat) -> Int16)
        добавить("DVDPlayback.DVDMenu.rawValue(DVDMenu)", "UInt32", "{ $0.rawValue } as @Sendable (DVDMenu) -> UInt32", { $0.rawValue } as @Sendable (DVDMenu) -> UInt32)
        добавить("DVDPlayback.DVDScanDirection.rawValue(DVDScanDirection)", "Int8", "{ $0.rawValue } as @Sendable (DVDScanDirection) -> Int8", { $0.rawValue } as @Sendable (DVDScanDirection) -> Int8)
        добавить("DVDPlayback.DVDScanRate.rawValue(DVDScanRate)", "Int16", "{ $0.rawValue } as @Sendable (DVDScanRate) -> Int16", { $0.rawValue } as @Sendable (DVDScanRate) -> Int16)
        добавить("DVDPlayback.DVDState.rawValue(DVDState)", "Int32", "{ $0.rawValue } as @Sendable (DVDState) -> Int32", { $0.rawValue } as @Sendable (DVDState) -> Int32)
        добавить("DVDPlayback.DVDUserNavigation.rawValue(DVDUserNavigation)", "UInt32", "{ $0.rawValue } as @Sendable (DVDUserNavigation) -> UInt32", { $0.rawValue } as @Sendable (DVDUserNavigation) -> UInt32)
    }
}
#endif
