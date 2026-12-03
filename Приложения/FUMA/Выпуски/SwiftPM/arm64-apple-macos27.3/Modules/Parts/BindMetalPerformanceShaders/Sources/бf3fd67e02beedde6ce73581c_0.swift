// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalPerformanceShaders
import ObjectiveC
import simd

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf3fd67e02beedde6ce73581c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalPerformanceShaders.MPSImageHistogramInfo.init(numberOfHistogramEntries:Int,histogramForAlpha:ObjectiveC.ObjCBool,minPixelValue:simd.vector_float4,maxPixelValue:simd.vector_float4)", "MPSImageHistogramInfo", "{ MPSImageHistogramInfo(numberOfHistogramEntries: $0, histogramForAlpha: $1, minPixelValue: $2, maxPixelValue: $3) } as @Sendable (Int, ObjectiveC.ObjCBool, simd.vector_float4, simd.vector_float4) -> MPSImageHistogramInfo", { MPSImageHistogramInfo(numberOfHistogramEntries: $0, histogramForAlpha: $1, minPixelValue: $2, maxPixelValue: $3) } as @Sendable (Int, ObjectiveC.ObjCBool, simd.vector_float4, simd.vector_float4) -> MPSImageHistogramInfo, зависимости: ["ObjectiveC", "simd"])
    }
}
#endif
