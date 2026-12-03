// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreVideo() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreVideo.CVAttachmentMode.rawValue(CVAttachmentMode)", "UInt32", "{ $0.rawValue } as @Sendable (CVAttachmentMode) -> UInt32", { $0.rawValue } as @Sendable (CVAttachmentMode) -> UInt32)
        добавить("CoreVideo.CVPixelBufferLockFlags.rawValue(CVPixelBufferLockFlags)", "UInt64", "{ $0.rawValue } as @Sendable (CVPixelBufferLockFlags) -> UInt64", { $0.rawValue } as @Sendable (CVPixelBufferLockFlags) -> UInt64)
        добавить("CoreVideo.CVPixelBufferPoolFlushFlags.rawValue(CVPixelBufferPoolFlushFlags)", "UInt64", "{ $0.rawValue } as @Sendable (CVPixelBufferPoolFlushFlags) -> UInt64", { $0.rawValue } as @Sendable (CVPixelBufferPoolFlushFlags) -> UInt64)
        добавить("CoreVideo.CVSMPTETimeFlags.rawValue(CVSMPTETimeFlags)", "UInt32", "{ $0.rawValue } as @Sendable (CVSMPTETimeFlags) -> UInt32", { $0.rawValue } as @Sendable (CVSMPTETimeFlags) -> UInt32)
        добавить("CoreVideo.CVSMPTETimeType.rawValue(CVSMPTETimeType)", "UInt32", "{ $0.rawValue } as @Sendable (CVSMPTETimeType) -> UInt32", { $0.rawValue } as @Sendable (CVSMPTETimeType) -> UInt32)
        добавить("CoreVideo.CVTimeFlags.rawValue(CVTimeFlags)", "Int32", "{ $0.rawValue } as @Sendable (CVTimeFlags) -> Int32", { $0.rawValue } as @Sendable (CVTimeFlags) -> Int32)
        добавить("CoreVideo.CVTimeStampFlags.rawValue(CVTimeStampFlags)", "UInt64", "{ $0.rawValue } as @Sendable (CVTimeStampFlags) -> UInt64", { $0.rawValue } as @Sendable (CVTimeStampFlags) -> UInt64)
    }
}
#endif
