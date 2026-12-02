// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalPerformanceShaders
import ObjectiveC
import simd

extension КаталогAPI {
    mutating func бf3fd67e02beedde6ce73581c() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MetalPerformanceShaders.MPSImageHistogramInfo.init(numberOfHistogramEntries:Int,histogramForAlpha:ObjectiveC.ObjCBool,minPixelValue:simd.vector_float4,maxPixelValue:simd.vector_float4)", "MPSImageHistogramInfo", "{ MPSImageHistogramInfo(numberOfHistogramEntries: $0, histogramForAlpha: $1, minPixelValue: $2, maxPixelValue: $3) } as @Sendable (Int, ObjectiveC.ObjCBool, simd.vector_float4, simd.vector_float4) -> MPSImageHistogramInfo", { MPSImageHistogramInfo(numberOfHistogramEntries: $0, histogramForAlpha: $1, minPixelValue: $2, maxPixelValue: $3) } as @Sendable (Int, ObjectiveC.ObjCBool, simd.vector_float4, simd.vector_float4) -> MPSImageHistogramInfo, зависимости: ["ObjectiveC", "simd"])
    }
}
