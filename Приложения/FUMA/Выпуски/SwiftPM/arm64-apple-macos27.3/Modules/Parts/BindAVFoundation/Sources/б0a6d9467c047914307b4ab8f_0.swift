// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreGraphics
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0a6d9467c047914307b4ab8f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVAssetImageGenerator.Images.Element.image(AVAssetImageGenerator.Images.Element) throws", "CoreGraphics.CGImage", "{ try $0.image } as @Sendable (AVAssetImageGenerator.Images.Element) throws -> CoreGraphics.CGImage", { try $0.image } as @Sendable (AVAssetImageGenerator.Images.Element) throws -> CoreGraphics.CGImage, зависимости: ["CoreGraphics"])
        добавить("AVFoundation.AVVideoCompositionInstruction.Configuration.backgroundColor(AVVideoCompositionInstruction.Configuration)", "CoreGraphics.CGColor?", "{ $0.backgroundColor } as @Sendable (AVVideoCompositionInstruction.Configuration) -> CoreGraphics.CGColor?", { $0.backgroundColor } as @Sendable (AVVideoCompositionInstruction.Configuration) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
        добавить("AVFoundation.AVVideoCompositionInstruction.backgroundColor(AVVideoCompositionInstruction)", "CoreGraphics.CGColor?", "{ $0.backgroundColor } as @Sendable (AVVideoCompositionInstruction) -> CoreGraphics.CGColor?", { $0.backgroundColor } as @Sendable (AVVideoCompositionInstruction) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
    }
}
#endif
