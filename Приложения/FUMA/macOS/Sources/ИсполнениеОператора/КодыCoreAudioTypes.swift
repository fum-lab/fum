// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreAudioTypes
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreAudioTypes() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreAudioTypes.AudioChannelBitmap.rawValue(AudioChannelBitmap)", "UInt32", "{ $0.rawValue } as @Sendable (AudioChannelBitmap) -> UInt32", { $0.rawValue } as @Sendable (AudioChannelBitmap) -> UInt32)
        добавить("CoreAudioTypes.AudioChannelCoordinateIndex.rawValue(AudioChannelCoordinateIndex)", "UInt32", "{ $0.rawValue } as @Sendable (AudioChannelCoordinateIndex) -> UInt32", { $0.rawValue } as @Sendable (AudioChannelCoordinateIndex) -> UInt32)
        добавить("CoreAudioTypes.AudioChannelFlags.rawValue(AudioChannelFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioChannelFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioChannelFlags) -> UInt32)
        добавить("CoreAudioTypes.AudioTimeStampFlags.rawValue(AudioTimeStampFlags)", "UInt32", "{ $0.rawValue } as @Sendable (AudioTimeStampFlags) -> UInt32", { $0.rawValue } as @Sendable (AudioTimeStampFlags) -> UInt32)
        добавить("CoreAudioTypes.MPEG4ObjectID.rawValue(MPEG4ObjectID)", "Int", "{ $0.rawValue } as @Sendable (MPEG4ObjectID) -> Int", { $0.rawValue } as @Sendable (MPEG4ObjectID) -> Int)
        добавить("CoreAudioTypes.SMPTETimeFlags.rawValue(SMPTETimeFlags)", "UInt32", "{ $0.rawValue } as @Sendable (SMPTETimeFlags) -> UInt32", { $0.rawValue } as @Sendable (SMPTETimeFlags) -> UInt32)
        добавить("CoreAudioTypes.SMPTETimeType.rawValue(SMPTETimeType)", "UInt32", "{ $0.rawValue } as @Sendable (SMPTETimeType) -> UInt32", { $0.rawValue } as @Sendable (SMPTETimeType) -> UInt32)
    }
}
#endif
