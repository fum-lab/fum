// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreImage
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe9db480841a7be204700c170_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreImage.CIImage.depthData(CIImage)", "AVFoundation.AVDepthData?", "{ $0.depthData } as @MainActor @Sendable (CIImage) -> AVFoundation.AVDepthData?", { $0.depthData } as @MainActor @Sendable (CIImage) -> AVFoundation.AVDepthData?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("CoreImage.CIImage.init(depthData:AVFoundation.AVDepthData)", "CIImage?", "{ CIImage(depthData: $0) } as @MainActor @Sendable (AVFoundation.AVDepthData) -> CIImage?", { CIImage(depthData: $0) } as @MainActor @Sendable (AVFoundation.AVDepthData) -> CIImage?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("CoreImage.CIImage.init(portaitEffectsMatte:AVFoundation.AVPortraitEffectsMatte)", "CIImage?", "{ CIImage(portaitEffectsMatte: $0) } as @MainActor @Sendable (AVFoundation.AVPortraitEffectsMatte) -> CIImage?", { CIImage(portaitEffectsMatte: $0) } as @MainActor @Sendable (AVFoundation.AVPortraitEffectsMatte) -> CIImage?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("CoreImage.CIImage.init(semanticSegmentationMatte:AVFoundation.AVSemanticSegmentationMatte)", "CIImage?", "{ CIImage(semanticSegmentationMatte: $0) } as @MainActor @Sendable (AVFoundation.AVSemanticSegmentationMatte) -> CIImage?", { CIImage(semanticSegmentationMatte: $0) } as @MainActor @Sendable (AVFoundation.AVSemanticSegmentationMatte) -> CIImage?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("CoreImage.CIImage.portraitEffectsMatte(CIImage)", "AVFoundation.AVPortraitEffectsMatte?", "{ $0.portraitEffectsMatte } as @MainActor @Sendable (CIImage) -> AVFoundation.AVPortraitEffectsMatte?", { $0.portraitEffectsMatte } as @MainActor @Sendable (CIImage) -> AVFoundation.AVPortraitEffectsMatte?, зависимости: ["AVFoundation"], главныйАктор: true)
        добавить("CoreImage.CIImage.semanticSegmentationMatte(CIImage)", "AVFoundation.AVSemanticSegmentationMatte?", "{ $0.semanticSegmentationMatte } as @MainActor @Sendable (CIImage) -> AVFoundation.AVSemanticSegmentationMatte?", { $0.semanticSegmentationMatte } as @MainActor @Sendable (CIImage) -> AVFoundation.AVSemanticSegmentationMatte?, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
