// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalFX

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б58dae1b89bc2689829036c87_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.!=(MTLFXSpatialScalerColorProcessingMode,MTLFXSpatialScalerColorProcessingMode)", "Bool", "{ $0 != $1 } as @Sendable (MTLFXSpatialScalerColorProcessingMode, MTLFXSpatialScalerColorProcessingMode) -> Bool", { $0 != $1 } as @Sendable (MTLFXSpatialScalerColorProcessingMode, MTLFXSpatialScalerColorProcessingMode) -> Bool)
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.hashValue(MTLFXSpatialScalerColorProcessingMode)", "Int", "{ $0.hashValue } as @Sendable (MTLFXSpatialScalerColorProcessingMode) -> Int", { $0.hashValue } as @Sendable (MTLFXSpatialScalerColorProcessingMode) -> Int)
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.hdr()", "MTLFXSpatialScalerColorProcessingMode", "{ MTLFXSpatialScalerColorProcessingMode.hdr } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode", { MTLFXSpatialScalerColorProcessingMode.hdr } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode)
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.init(rawValue:Int)", "MTLFXSpatialScalerColorProcessingMode?", "{ MTLFXSpatialScalerColorProcessingMode(rawValue: $0) } as @Sendable (Int) -> MTLFXSpatialScalerColorProcessingMode?", { MTLFXSpatialScalerColorProcessingMode(rawValue: $0) } as @Sendable (Int) -> MTLFXSpatialScalerColorProcessingMode?)
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.linear()", "MTLFXSpatialScalerColorProcessingMode", "{ MTLFXSpatialScalerColorProcessingMode.linear } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode", { MTLFXSpatialScalerColorProcessingMode.linear } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode)
        добавить("MetalFX.MTLFXSpatialScalerColorProcessingMode.perceptual()", "MTLFXSpatialScalerColorProcessingMode", "{ MTLFXSpatialScalerColorProcessingMode.perceptual } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode", { MTLFXSpatialScalerColorProcessingMode.perceptual } as @Sendable () -> MTLFXSpatialScalerColorProcessingMode)
        добавить("MetalFX.MTLFXSpatialScalerDescriptor.colorProcessingMode(MTLFXSpatialScalerDescriptor)", "MTLFXSpatialScalerColorProcessingMode", "{ $0.colorProcessingMode } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> MTLFXSpatialScalerColorProcessingMode", { $0.colorProcessingMode } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> MTLFXSpatialScalerColorProcessingMode, главныйАктор: true)
        добавитьИзменение("MetalFX.MTLFXSpatialScalerDescriptor.colorProcessingMode(MTLFXSpatialScalerDescriptor,MTLFXSpatialScalerColorProcessingMode) set", "Void", "{ $0.colorProcessingMode = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, MTLFXSpatialScalerColorProcessingMode) -> Void", { $0.colorProcessingMode = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, MTLFXSpatialScalerColorProcessingMode) -> Void, главныйАктор: true)
        добавить("MetalFX.MTLFXSpatialScalerDescriptor.inputHeight(MTLFXSpatialScalerDescriptor)", "Int", "{ $0.inputHeight } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int", { $0.inputHeight } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int, главныйАктор: true)
        добавитьИзменение("MetalFX.MTLFXSpatialScalerDescriptor.inputHeight(MTLFXSpatialScalerDescriptor,Int) set", "Void", "{ $0.inputHeight = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void", { $0.inputHeight = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void, главныйАктор: true)
        добавить("MetalFX.MTLFXSpatialScalerDescriptor.inputWidth(MTLFXSpatialScalerDescriptor)", "Int", "{ $0.inputWidth } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int", { $0.inputWidth } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int, главныйАктор: true)
        добавитьИзменение("MetalFX.MTLFXSpatialScalerDescriptor.inputWidth(MTLFXSpatialScalerDescriptor,Int) set", "Void", "{ $0.inputWidth = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void", { $0.inputWidth = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void, главныйАктор: true)
        добавить("MetalFX.MTLFXSpatialScalerDescriptor.outputHeight(MTLFXSpatialScalerDescriptor)", "Int", "{ $0.outputHeight } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int", { $0.outputHeight } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int, главныйАктор: true)
        добавитьИзменение("MetalFX.MTLFXSpatialScalerDescriptor.outputHeight(MTLFXSpatialScalerDescriptor,Int) set", "Void", "{ $0.outputHeight = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void", { $0.outputHeight = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void, главныйАктор: true)
        добавить("MetalFX.MTLFXSpatialScalerDescriptor.outputWidth(MTLFXSpatialScalerDescriptor)", "Int", "{ $0.outputWidth } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int", { $0.outputWidth } as @MainActor @Sendable (MTLFXSpatialScalerDescriptor) -> Int, главныйАктор: true)
        добавитьИзменение("MetalFX.MTLFXSpatialScalerDescriptor.outputWidth(MTLFXSpatialScalerDescriptor,Int) set", "Void", "{ $0.outputWidth = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void", { $0.outputWidth = $1 } as @MainActor @Sendable (inout MTLFXSpatialScalerDescriptor, Int) -> Void, главныйАктор: true)
    }
}
#endif
