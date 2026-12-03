// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreMedia
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreMedia() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreMedia.CMFormatDescription.Extensions.Value.MPEG2VideoProfile.rawValue(CMFormatDescription.Extensions.Value.MPEG2VideoProfile)", "UInt32", "{ $0.rawValue } as @Sendable (CMFormatDescription.Extensions.Value.MPEG2VideoProfile) -> UInt32", { $0.rawValue } as @Sendable (CMFormatDescription.Extensions.Value.MPEG2VideoProfile) -> UInt32)
        добавить("CoreMedia.CMPackingType.rawValue(CMPackingType)", "UInt64", "{ $0.rawValue } as @Sendable (CMPackingType) -> UInt64", { $0.rawValue } as @Sendable (CMPackingType) -> UInt64)
        добавить("CoreMedia.CMProjectionType.rawValue(CMProjectionType)", "UInt64", "{ $0.rawValue } as @Sendable (CMProjectionType) -> UInt64", { $0.rawValue } as @Sendable (CMProjectionType) -> UInt64)
        добавить("CoreMedia.CMStereoViewComponents.rawValue(CMStereoViewComponents)", "UInt64", "{ $0.rawValue } as @Sendable (CMStereoViewComponents) -> UInt64", { $0.rawValue } as @Sendable (CMStereoViewComponents) -> UInt64)
        добавить("CoreMedia.CMStereoViewInterpretationOptions.rawValue(CMStereoViewInterpretationOptions)", "UInt64", "{ $0.rawValue } as @Sendable (CMStereoViewInterpretationOptions) -> UInt64", { $0.rawValue } as @Sendable (CMStereoViewInterpretationOptions) -> UInt64)
        добавить("CoreMedia.CMTimeFlags.rawValue(CMTimeFlags)", "UInt32", "{ $0.rawValue } as @Sendable (CMTimeFlags) -> UInt32", { $0.rawValue } as @Sendable (CMTimeFlags) -> UInt32)
        добавить("CoreMedia.CMTimeRoundingMethod.rawValue(CMTimeRoundingMethod)", "UInt32", "{ $0.rawValue } as @Sendable (CMTimeRoundingMethod) -> UInt32", { $0.rawValue } as @Sendable (CMTimeRoundingMethod) -> UInt32)
    }
}
#endif
