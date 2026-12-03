// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import VideoToolbox

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бea0dab81cc12dced2f30e22f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VideoToolbox.VTExtensionPropertiesKey.init(rawValue:CoreFoundation.CFString)", "VTExtensionPropertiesKey", "{ VTExtensionPropertiesKey(rawValue: $0) } as @MainActor @Sendable (CoreFoundation.CFString) -> VTExtensionPropertiesKey", { VTExtensionPropertiesKey(rawValue: $0) } as @MainActor @Sendable (CoreFoundation.CFString) -> VTExtensionPropertiesKey, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTCompressionPropertyKey_RecommendedParallelizationLimit() get", "CoreFoundation.CFString", "{ VideoToolbox.kVTCompressionPropertyKey_RecommendedParallelizationLimit } as @MainActor @Sendable () -> CoreFoundation.CFString", { VideoToolbox.kVTCompressionPropertyKey_RecommendedParallelizationLimit } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTCompressionPropertyKey_SpatialAdaptiveQPLevel() get", "CoreFoundation.CFString", "{ VideoToolbox.kVTCompressionPropertyKey_SpatialAdaptiveQPLevel } as @MainActor @Sendable () -> CoreFoundation.CFString", { VideoToolbox.kVTCompressionPropertyKey_SpatialAdaptiveQPLevel } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTCompressionPropertyKey_SuggestedLookAheadFrameCount() get", "CoreFoundation.CFString", "{ VideoToolbox.kVTCompressionPropertyKey_SuggestedLookAheadFrameCount } as @MainActor @Sendable () -> CoreFoundation.CFString", { VideoToolbox.kVTCompressionPropertyKey_SuggestedLookAheadFrameCount } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTDecompressionPropertyKey_DecoderProducesRAWOutput() get", "CoreFoundation.CFString", "{ VideoToolbox.kVTDecompressionPropertyKey_DecoderProducesRAWOutput } as @MainActor @Sendable () -> CoreFoundation.CFString", { VideoToolbox.kVTDecompressionPropertyKey_DecoderProducesRAWOutput } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTDecompressionPropertyKey_RequestRAWOutput() get", "CoreFoundation.CFString", "{ VideoToolbox.kVTDecompressionPropertyKey_RequestRAWOutput } as @MainActor @Sendable () -> CoreFoundation.CFString", { VideoToolbox.kVTDecompressionPropertyKey_RequestRAWOutput } as @MainActor @Sendable () -> CoreFoundation.CFString, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTRAWProcessingPropertyKey_MetadataForSidecarFile() get", "CoreFoundation.CFString?", "{ VideoToolbox.kVTRAWProcessingPropertyKey_MetadataForSidecarFile } as @MainActor @Sendable () -> CoreFoundation.CFString?", { VideoToolbox.kVTRAWProcessingPropertyKey_MetadataForSidecarFile } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
        добавить("VideoToolbox.kVTRAWProcessingPropertyKey_OutputColorAttachments() get", "CoreFoundation.CFString?", "{ VideoToolbox.kVTRAWProcessingPropertyKey_OutputColorAttachments } as @MainActor @Sendable () -> CoreFoundation.CFString?", { VideoToolbox.kVTRAWProcessingPropertyKey_OutputColorAttachments } as @MainActor @Sendable () -> CoreFoundation.CFString?, зависимости: ["CoreFoundation"], главныйАктор: true)
    }
}
#endif
