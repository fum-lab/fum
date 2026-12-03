// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import QuartzCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б03086eb03baaf6325bb61123_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVVideoCompositionCoreAnimationTool.Configuration.containingLayer(AVVideoCompositionCoreAnimationTool.Configuration)", "QuartzCore.CALayer", "{ $0.containingLayer } as @MainActor @Sendable (AVVideoCompositionCoreAnimationTool.Configuration) -> QuartzCore.CALayer", { $0.containingLayer } as @MainActor @Sendable (AVVideoCompositionCoreAnimationTool.Configuration) -> QuartzCore.CALayer, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVVideoCompositionCoreAnimationTool.Configuration.init(postProcessingAsVideoLayer:QuartzCore.CALayer,containingLayer:QuartzCore.CALayer)", "AVVideoCompositionCoreAnimationTool.Configuration", "{ AVVideoCompositionCoreAnimationTool.Configuration(postProcessingAsVideoLayer: $0, containingLayer: $1) } as @MainActor @Sendable (QuartzCore.CALayer, QuartzCore.CALayer) -> AVVideoCompositionCoreAnimationTool.Configuration", { AVVideoCompositionCoreAnimationTool.Configuration(postProcessingAsVideoLayer: $0, containingLayer: $1) } as @MainActor @Sendable (QuartzCore.CALayer, QuartzCore.CALayer) -> AVVideoCompositionCoreAnimationTool.Configuration, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVVideoCompositionCoreAnimationTool.Configuration.init(postProcessingAsVideoLayers:[QuartzCore.CALayer],containingLayer:QuartzCore.CALayer)", "AVVideoCompositionCoreAnimationTool.Configuration", "{ AVVideoCompositionCoreAnimationTool.Configuration(postProcessingAsVideoLayers: $0, containingLayer: $1) } as @MainActor @Sendable ([QuartzCore.CALayer], QuartzCore.CALayer) -> AVVideoCompositionCoreAnimationTool.Configuration", { AVVideoCompositionCoreAnimationTool.Configuration(postProcessingAsVideoLayers: $0, containingLayer: $1) } as @MainActor @Sendable ([QuartzCore.CALayer], QuartzCore.CALayer) -> AVVideoCompositionCoreAnimationTool.Configuration, зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVVideoCompositionCoreAnimationTool.Configuration.layers(AVVideoCompositionCoreAnimationTool.Configuration)", "[QuartzCore.CALayer]", "{ $0.layers } as @MainActor @Sendable (AVVideoCompositionCoreAnimationTool.Configuration) -> [QuartzCore.CALayer]", { $0.layers } as @MainActor @Sendable (AVVideoCompositionCoreAnimationTool.Configuration) -> [QuartzCore.CALayer], зависимости: ["QuartzCore"], главныйАктор: true)
        добавить("AVFoundation.AVVideoCompositionCoreAnimationTool.init(postProcessingAsVideoLayers:[QuartzCore.CALayer],in:QuartzCore.CALayer)", "AVVideoCompositionCoreAnimationTool", "{ AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayers: $0, in: $1) } as @MainActor @Sendable ([QuartzCore.CALayer], QuartzCore.CALayer) -> AVVideoCompositionCoreAnimationTool", { AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayers: $0, in: $1) } as @MainActor @Sendable ([QuartzCore.CALayer], QuartzCore.CALayer) -> AVVideoCompositionCoreAnimationTool, зависимости: ["QuartzCore"], главныйАктор: true)
    }
}
#endif
