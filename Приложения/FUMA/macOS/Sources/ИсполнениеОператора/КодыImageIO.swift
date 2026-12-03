// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import ImageIO

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыImageIO() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("ImageIO.CGImageAnimationStatus.rawValue(CGImageAnimationStatus)", "Int32", "{ $0.rawValue } as @Sendable (CGImageAnimationStatus) -> Int32", { $0.rawValue } as @Sendable (CGImageAnimationStatus) -> Int32)
        добавить("ImageIO.CGImageMetadataErrors.rawValue(CGImageMetadataErrors)", "Int32", "{ $0.rawValue } as @Sendable (CGImageMetadataErrors) -> Int32", { $0.rawValue } as @Sendable (CGImageMetadataErrors) -> Int32)
        добавить("ImageIO.CGImageMetadataType.rawValue(CGImageMetadataType)", "Int32", "{ $0.rawValue } as @Sendable (CGImageMetadataType) -> Int32", { $0.rawValue } as @Sendable (CGImageMetadataType) -> Int32)
        добавить("ImageIO.CGImagePropertyOrientation.rawValue(CGImagePropertyOrientation)", "UInt32", "{ $0.rawValue } as @Sendable (CGImagePropertyOrientation) -> UInt32", { $0.rawValue } as @Sendable (CGImagePropertyOrientation) -> UInt32)
        добавить("ImageIO.CGImagePropertyTGACompression.rawValue(CGImagePropertyTGACompression)", "UInt32", "{ $0.rawValue } as @Sendable (CGImagePropertyTGACompression) -> UInt32", { $0.rawValue } as @Sendable (CGImagePropertyTGACompression) -> UInt32)
        добавить("ImageIO.CGImageSourceStatus.rawValue(CGImageSourceStatus)", "Int32", "{ $0.rawValue } as @Sendable (CGImageSourceStatus) -> Int32", { $0.rawValue } as @Sendable (CGImageSourceStatus) -> Int32)
    }
}
#endif
