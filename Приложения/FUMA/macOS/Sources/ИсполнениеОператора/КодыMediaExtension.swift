// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaExtension

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMediaExtension() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MediaExtension.MEDecodeFrameStatus.rawValue(MEDecodeFrameStatus)", "UInt", "{ $0.rawValue } as @Sendable (MEDecodeFrameStatus) -> UInt", { $0.rawValue } as @Sendable (MEDecodeFrameStatus) -> UInt)
        добавить("MediaExtension.MEError.Code.rawValue(MEError.Code)", "Int", "{ $0.rawValue } as @Sendable (MEError.Code) -> Int", { $0.rawValue } as @Sendable (MEError.Code) -> Int)
        добавить("MediaExtension.MEFileInfo.FragmentsStatus.rawValue(MEFileInfo.FragmentsStatus)", "Int", "{ $0.rawValue } as @Sendable (MEFileInfo.FragmentsStatus) -> Int", { $0.rawValue } as @Sendable (MEFileInfo.FragmentsStatus) -> Int)
        добавить("MediaExtension.MEFormatReaderParseAdditionalFragmentsStatus.rawValue(MEFormatReaderParseAdditionalFragmentsStatus)", "UInt", "{ $0.rawValue } as @Sendable (MEFormatReaderParseAdditionalFragmentsStatus) -> UInt", { $0.rawValue } as @Sendable (MEFormatReaderParseAdditionalFragmentsStatus) -> UInt)
    }
}
#endif
