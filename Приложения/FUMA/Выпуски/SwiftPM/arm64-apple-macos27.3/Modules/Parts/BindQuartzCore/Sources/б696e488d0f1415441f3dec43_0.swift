// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import QuartzCore

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б696e488d0f1415441f3dec43_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("QuartzCore.CAEDRMetadata.hdr10(displayInfo:Foundation.Data?,contentInfo:Foundation.Data?,opticalOutputScale:Float)", "CAEDRMetadata", "{ CAEDRMetadata.hdr10(displayInfo: $0, contentInfo: $1, opticalOutputScale: $2) } as @MainActor @Sendable (Foundation.Data?, Foundation.Data?, Float) -> CAEDRMetadata", { CAEDRMetadata.hdr10(displayInfo: $0, contentInfo: $1, opticalOutputScale: $2) } as @MainActor @Sendable (Foundation.Data?, Foundation.Data?, Float) -> CAEDRMetadata, главныйАктор: true)
        добавить("QuartzCore.CAEDRMetadata.hdr10(minLuminance:Float,maxLuminance:Float,opticalOutputScale:Float)", "CAEDRMetadata", "{ CAEDRMetadata.hdr10(minLuminance: $0, maxLuminance: $1, opticalOutputScale: $2) } as @MainActor @Sendable (Float, Float, Float) -> CAEDRMetadata", { CAEDRMetadata.hdr10(minLuminance: $0, maxLuminance: $1, opticalOutputScale: $2) } as @MainActor @Sendable (Float, Float, Float) -> CAEDRMetadata, главныйАктор: true)
        добавить("QuartzCore.CAEDRMetadata.hlg()", "CAEDRMetadata", "{ CAEDRMetadata.hlg } as @MainActor @Sendable () -> CAEDRMetadata", { CAEDRMetadata.hlg } as @MainActor @Sendable () -> CAEDRMetadata, главныйАктор: true)
        добавить("QuartzCore.CAEDRMetadata.hlg(ambientViewingEnvironment:Foundation.Data)", "CAEDRMetadata", "{ CAEDRMetadata.hlg(ambientViewingEnvironment: $0) } as @MainActor @Sendable (Foundation.Data) -> CAEDRMetadata", { CAEDRMetadata.hlg(ambientViewingEnvironment: $0) } as @MainActor @Sendable (Foundation.Data) -> CAEDRMetadata, главныйАктор: true)
        добавить("QuartzCore.CAEDRMetadata.init(coder:Foundation.NSCoder)", "CAEDRMetadata?", "{ CAEDRMetadata(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CAEDRMetadata?", { CAEDRMetadata(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CAEDRMetadata?, главныйАктор: true)
        добавить("QuartzCore.CAEDRMetadata.isAvailable()", "Bool", "{ CAEDRMetadata.isAvailable } as @Sendable () -> Bool", { CAEDRMetadata.isAvailable } as @Sendable () -> Bool)
        добавить("QuartzCore.CAMetalLayer.edrMetadata(CAMetalLayer)", "CAEDRMetadata?", "{ $0.edrMetadata } as @MainActor @Sendable (CAMetalLayer) -> CAEDRMetadata?", { $0.edrMetadata } as @MainActor @Sendable (CAMetalLayer) -> CAEDRMetadata?, главныйАктор: true)
        добавитьИзменение("QuartzCore.CAMetalLayer.edrMetadata(CAMetalLayer,CAEDRMetadata?) set", "Void", "{ $0.edrMetadata = $1 } as @MainActor @Sendable (inout CAMetalLayer, CAEDRMetadata?) -> Void", { $0.edrMetadata = $1 } as @MainActor @Sendable (inout CAMetalLayer, CAEDRMetadata?) -> Void, главныйАктор: true)
        добавить("QuartzCore.CAMetalLayer.wantsExtendedDynamicRangeContent(CAMetalLayer)", "Bool", "{ $0.wantsExtendedDynamicRangeContent } as @MainActor @Sendable (CAMetalLayer) -> Bool", { $0.wantsExtendedDynamicRangeContent } as @MainActor @Sendable (CAMetalLayer) -> Bool, главныйАктор: true)
        добавитьИзменение("QuartzCore.CAMetalLayer.wantsExtendedDynamicRangeContent(CAMetalLayer,Bool) set", "Void", "{ $0.wantsExtendedDynamicRangeContent = $1 } as @MainActor @Sendable (inout CAMetalLayer, Bool) -> Void", { $0.wantsExtendedDynamicRangeContent = $1 } as @MainActor @Sendable (inout CAMetalLayer, Bool) -> Void, главныйАктор: true)
    }
}
#endif
