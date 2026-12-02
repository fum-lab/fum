// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalPerformanceShaders
import ObjectiveC

extension КаталогAPI {
    mutating func бa4adb7ade9c5903ef94488f0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalPerformanceShaders.MPSImageDescriptor.copy(MPSImageDescriptor,ObjectiveC.NSZone?)", "MPSImageDescriptor", "{ $0.copy(with: $1) } as @MainActor @Sendable (MPSImageDescriptor, ObjectiveC.NSZone?) -> MPSImageDescriptor", { $0.copy(with: $1) } as @MainActor @Sendable (MPSImageDescriptor, ObjectiveC.NSZone?) -> MPSImageDescriptor, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("MetalPerformanceShaders.MPSImageHistogramInfo.histogramForAlpha(MPSImageHistogramInfo)", "ObjectiveC.ObjCBool", "{ $0.histogramForAlpha } as @Sendable (MPSImageHistogramInfo) -> ObjectiveC.ObjCBool", { $0.histogramForAlpha } as @Sendable (MPSImageHistogramInfo) -> ObjectiveC.ObjCBool, зависимости: ["ObjectiveC"])
    }
}
