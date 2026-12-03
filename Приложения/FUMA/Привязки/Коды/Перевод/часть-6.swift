// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Accelerate
import Foundation
@MainActor func часть990(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.AccelerateMatrixOrder.columnMajor()", { AccelerateMatrixOrder.columnMajor } as @Sendable () -> AccelerateMatrixOrder)
    } else {
        try обработать("Accelerate.AccelerateMatrixOrder.columnMajor()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.AccelerateMatrixOrder.rawValue(AccelerateMatrixOrder)", { $0.rawValue } as @Sendable (AccelerateMatrixOrder) -> Int)
    } else {
        try обработать("Accelerate.AccelerateMatrixOrder.rawValue(AccelerateMatrixOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть993(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.AccelerateMatrixOrder.init(rawValue:Int)", { AccelerateMatrixOrder(rawValue: $0) } as @Sendable (Int) -> AccelerateMatrixOrder?)
    } else {
        try обработать("Accelerate.AccelerateMatrixOrder.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.AccelerateMatrixOrder.rawValue(AccelerateMatrixOrder)", { $0.rawValue } as @Sendable (AccelerateMatrixOrder) -> Int)
    } else {
        try обработать("Accelerate.AccelerateMatrixOrder.rawValue(AccelerateMatrixOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть996(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BLAS.ThreadingModel.multiThreaded()", { BLAS.ThreadingModel.multiThreaded } as @MainActor @Sendable () -> BLAS.ThreadingModel)
    } else {
        try обработать("Accelerate.BLAS.ThreadingModel.multiThreaded()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BLAS.ThreadingModel.rawValue(BLAS.ThreadingModel)", { $0.rawValue } as @MainActor @Sendable (BLAS.ThreadingModel) -> UInt32)
    } else {
        try обработать("Accelerate.BLAS.ThreadingModel.rawValue(BLAS.ThreadingModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть999(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BLAS.ThreadingModel.init(rawValue:UInt32)", { BLAS.ThreadingModel(rawValue: $0) } as @MainActor @Sendable (UInt32) -> BLAS.ThreadingModel)
    } else {
        try обработать("Accelerate.BLAS.ThreadingModel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BLAS.ThreadingModel.rawValue(BLAS.ThreadingModel)", { $0.rawValue } as @MainActor @Sendable (BLAS.ThreadingModel) -> UInt32)
    } else {
        try обработать("Accelerate.BLAS.ThreadingModel.rawValue(BLAS.ThreadingModel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1002(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BLAS_THREADING.init(rawValue:UInt32)", { BLAS_THREADING(rawValue: $0) } as @Sendable (UInt32) -> BLAS_THREADING)
    } else {
        try обработать("Accelerate.BLAS_THREADING.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BLAS_THREADING.rawValue(BLAS_THREADING)", { $0.rawValue } as @Sendable (BLAS_THREADING) -> UInt32)
    } else {
        try обработать("Accelerate.BLAS_THREADING.rawValue(BLAS_THREADING)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1005(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSActivationFunction.init(rawValue:UInt32)", { BNNSActivationFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSActivationFunction)
    } else {
        try обработать("Accelerate.BNNSActivationFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSActivationFunction.rawValue(BNNSActivationFunction)", { $0.rawValue } as @Sendable (BNNSActivationFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSActivationFunction.rawValue(BNNSActivationFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1008(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSArithmeticFunction.init(rawValue:UInt32)", { BNNSArithmeticFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSArithmeticFunction)
    } else {
        try обработать("Accelerate.BNNSArithmeticFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSArithmeticFunction.rawValue(BNNSArithmeticFunction)", { $0.rawValue } as @Sendable (BNNSArithmeticFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSArithmeticFunction.rawValue(BNNSArithmeticFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1011(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSBoxCoordinateMode.init(rawValue:UInt32)", { BNNSBoxCoordinateMode(rawValue: $0) } as @Sendable (UInt32) -> BNNSBoxCoordinateMode)
    } else {
        try обработать("Accelerate.BNNSBoxCoordinateMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSBoxCoordinateMode.rawValue(BNNSBoxCoordinateMode)", { $0.rawValue } as @Sendable (BNNSBoxCoordinateMode) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSBoxCoordinateMode.rawValue(BNNSBoxCoordinateMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1014(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDataLayout.init(rawValue:UInt32)", { BNNSDataLayout(rawValue: $0) } as @Sendable (UInt32) -> BNNSDataLayout)
    } else {
        try обработать("Accelerate.BNNSDataLayout.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDataLayout.rawValue(BNNSDataLayout)", { $0.rawValue } as @Sendable (BNNSDataLayout) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSDataLayout.rawValue(BNNSDataLayout)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1017(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDataType.float()", { BNNSDataType.float } as @Sendable () -> BNNSDataType)
    } else {
        try обработать("Accelerate.BNNSDataType.float()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDataType.rawValue(BNNSDataType)", { $0.rawValue } as @Sendable (BNNSDataType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSDataType.rawValue(BNNSDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1020(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDataType.init(rawValue:UInt32)", { BNNSDataType(rawValue: $0) } as @Sendable (UInt32) -> BNNSDataType)
    } else {
        try обработать("Accelerate.BNNSDataType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDataType.rawValue(BNNSDataType)", { $0.rawValue } as @Sendable (BNNSDataType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSDataType.rawValue(BNNSDataType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1023(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDescriptorType.init(rawValue:UInt32)", { BNNSDescriptorType(rawValue: $0) } as @Sendable (UInt32) -> BNNSDescriptorType)
    } else {
        try обработать("Accelerate.BNNSDescriptorType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSDescriptorType.rawValue(BNNSDescriptorType)", { $0.rawValue } as @Sendable (BNNSDescriptorType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSDescriptorType.rawValue(BNNSDescriptorType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1026(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSEmbeddingFlags.init(rawValue:UInt32)", { BNNSEmbeddingFlags(rawValue: $0) } as @Sendable (UInt32) -> BNNSEmbeddingFlags)
    } else {
        try обработать("Accelerate.BNNSEmbeddingFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSEmbeddingFlags.rawValue(BNNSEmbeddingFlags)", { $0.rawValue } as @Sendable (BNNSEmbeddingFlags) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSEmbeddingFlags.rawValue(BNNSEmbeddingFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1029(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSFilterType.init(rawValue:UInt32)", { BNNSFilterType(rawValue: $0) } as @Sendable (UInt32) -> BNNSFilterType)
    } else {
        try обработать("Accelerate.BNNSFilterType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSFilterType.rawValue(BNNSFilterType)", { $0.rawValue } as @Sendable (BNNSFilterType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSFilterType.rawValue(BNNSFilterType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1032(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSFlags.useClientPointer()", { BNNSFlags.useClientPointer } as @Sendable () -> BNNSFlags)
    } else {
        try обработать("Accelerate.BNNSFlags.useClientPointer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSFlags.rawValue(BNNSFlags)", { $0.rawValue } as @Sendable (BNNSFlags) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSFlags.rawValue(BNNSFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1035(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSFlags.init(rawValue:UInt32)", { BNNSFlags(rawValue: $0) } as @Sendable (UInt32) -> BNNSFlags)
    } else {
        try обработать("Accelerate.BNNSFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSFlags.rawValue(BNNSFlags)", { $0.rawValue } as @Sendable (BNNSFlags) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSFlags.rawValue(BNNSFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1038(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphArgumentIntent.init(rawValue:UInt32)", { BNNSGraphArgumentIntent(rawValue: $0) } as @Sendable (UInt32) -> BNNSGraphArgumentIntent)
    } else {
        try обработать("Accelerate.BNNSGraphArgumentIntent.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphArgumentIntent.rawValue(BNNSGraphArgumentIntent)", { $0.rawValue } as @Sendable (BNNSGraphArgumentIntent) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSGraphArgumentIntent.rawValue(BNNSGraphArgumentIntent)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1041(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphArgumentType.init(rawValue:UInt32)", { BNNSGraphArgumentType(rawValue: $0) } as @Sendable (UInt32) -> BNNSGraphArgumentType)
    } else {
        try обработать("Accelerate.BNNSGraphArgumentType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphArgumentType.rawValue(BNNSGraphArgumentType)", { $0.rawValue } as @Sendable (BNNSGraphArgumentType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSGraphArgumentType.rawValue(BNNSGraphArgumentType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1044(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphMessageLevel.init(rawValue:UInt32)", { BNNSGraphMessageLevel(rawValue: $0) } as @Sendable (UInt32) -> BNNSGraphMessageLevel)
    } else {
        try обработать("Accelerate.BNNSGraphMessageLevel.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphMessageLevel.rawValue(BNNSGraphMessageLevel)", { $0.rawValue } as @Sendable (BNNSGraphMessageLevel) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSGraphMessageLevel.rawValue(BNNSGraphMessageLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1047(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphOptimizationPreference.init(rawValue:UInt32)", { BNNSGraphOptimizationPreference(rawValue: $0) } as @Sendable (UInt32) -> BNNSGraphOptimizationPreference)
    } else {
        try обработать("Accelerate.BNNSGraphOptimizationPreference.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSGraphOptimizationPreference.rawValue(BNNSGraphOptimizationPreference)", { $0.rawValue } as @Sendable (BNNSGraphOptimizationPreference) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSGraphOptimizationPreference.rawValue(BNNSGraphOptimizationPreference)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1050(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSInterpolationMethod.init(rawValue:UInt32)", { BNNSInterpolationMethod(rawValue: $0) } as @Sendable (UInt32) -> BNNSInterpolationMethod)
    } else {
        try обработать("Accelerate.BNNSInterpolationMethod.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSInterpolationMethod.rawValue(BNNSInterpolationMethod)", { $0.rawValue } as @Sendable (BNNSInterpolationMethod) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSInterpolationMethod.rawValue(BNNSInterpolationMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1053(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLayerFlags.init(rawValue:UInt32)", { BNNSLayerFlags(rawValue: $0) } as @Sendable (UInt32) -> BNNSLayerFlags)
    } else {
        try обработать("Accelerate.BNNSLayerFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLayerFlags.rawValue(BNNSLayerFlags)", { $0.rawValue } as @Sendable (BNNSLayerFlags) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSLayerFlags.rawValue(BNNSLayerFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1056(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLinearSamplingMode.init(rawValue:UInt32)", { BNNSLinearSamplingMode(rawValue: $0) } as @Sendable (UInt32) -> BNNSLinearSamplingMode)
    } else {
        try обработать("Accelerate.BNNSLinearSamplingMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLinearSamplingMode.rawValue(BNNSLinearSamplingMode)", { $0.rawValue } as @Sendable (BNNSLinearSamplingMode) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSLinearSamplingMode.rawValue(BNNSLinearSamplingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1059(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLossFunction.init(rawValue:UInt32)", { BNNSLossFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSLossFunction)
    } else {
        try обработать("Accelerate.BNNSLossFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLossFunction.rawValue(BNNSLossFunction)", { $0.rawValue } as @Sendable (BNNSLossFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSLossFunction.rawValue(BNNSLossFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1062(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLossReductionFunction.init(rawValue:UInt32)", { BNNSLossReductionFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSLossReductionFunction)
    } else {
        try обработать("Accelerate.BNNSLossReductionFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSLossReductionFunction.rawValue(BNNSLossReductionFunction)", { $0.rawValue } as @Sendable (BNNSLossReductionFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSLossReductionFunction.rawValue(BNNSLossReductionFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1065(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSNDArrayFlags.init(rawValue:UInt32)", { BNNSNDArrayFlags(rawValue: $0) } as @Sendable (UInt32) -> BNNSNDArrayFlags)
    } else {
        try обработать("Accelerate.BNNSNDArrayFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSNDArrayFlags.rawValue(BNNSNDArrayFlags)", { $0.rawValue } as @Sendable (BNNSNDArrayFlags) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSNDArrayFlags.rawValue(BNNSNDArrayFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1068(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSNormType.init(rawValue:UInt32)", { BNNSNormType(rawValue: $0) } as @Sendable (UInt32) -> BNNSNormType)
    } else {
        try обработать("Accelerate.BNNSNormType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSNormType.rawValue(BNNSNormType)", { $0.rawValue } as @Sendable (BNNSNormType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSNormType.rawValue(BNNSNormType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1071(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerClippingFunction.init(rawValue:UInt32)", { BNNSOptimizerClippingFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSOptimizerClippingFunction)
    } else {
        try обработать("Accelerate.BNNSOptimizerClippingFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerClippingFunction.rawValue(BNNSOptimizerClippingFunction)", { $0.rawValue } as @Sendable (BNNSOptimizerClippingFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSOptimizerClippingFunction.rawValue(BNNSOptimizerClippingFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1074(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerFunction.init(rawValue:UInt32)", { BNNSOptimizerFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSOptimizerFunction)
    } else {
        try обработать("Accelerate.BNNSOptimizerFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerFunction.rawValue(BNNSOptimizerFunction)", { $0.rawValue } as @Sendable (BNNSOptimizerFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSOptimizerFunction.rawValue(BNNSOptimizerFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1077(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerRegularizationFunction.init(rawValue:UInt32)", { BNNSOptimizerRegularizationFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSOptimizerRegularizationFunction)
    } else {
        try обработать("Accelerate.BNNSOptimizerRegularizationFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerRegularizationFunction.rawValue(BNNSOptimizerRegularizationFunction)", { $0.rawValue } as @Sendable (BNNSOptimizerRegularizationFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSOptimizerRegularizationFunction.rawValue(BNNSOptimizerRegularizationFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1080(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerSGDMomentumVariant.init(rawValue:UInt32)", { BNNSOptimizerSGDMomentumVariant(rawValue: $0) } as @Sendable (UInt32) -> BNNSOptimizerSGDMomentumVariant)
    } else {
        try обработать("Accelerate.BNNSOptimizerSGDMomentumVariant.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSOptimizerSGDMomentumVariant.rawValue(BNNSOptimizerSGDMomentumVariant)", { $0.rawValue } as @Sendable (BNNSOptimizerSGDMomentumVariant) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSOptimizerSGDMomentumVariant.rawValue(BNNSOptimizerSGDMomentumVariant)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1083(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSPaddingMode.init(rawValue:UInt32)", { BNNSPaddingMode(rawValue: $0) } as @Sendable (UInt32) -> BNNSPaddingMode)
    } else {
        try обработать("Accelerate.BNNSPaddingMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSPaddingMode.rawValue(BNNSPaddingMode)", { $0.rawValue } as @Sendable (BNNSPaddingMode) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSPaddingMode.rawValue(BNNSPaddingMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1086(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSPointerSpecifier.init(rawValue:UInt32)", { BNNSPointerSpecifier(rawValue: $0) } as @Sendable (UInt32) -> BNNSPointerSpecifier)
    } else {
        try обработать("Accelerate.BNNSPointerSpecifier.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSPointerSpecifier.rawValue(BNNSPointerSpecifier)", { $0.rawValue } as @Sendable (BNNSPointerSpecifier) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSPointerSpecifier.rawValue(BNNSPointerSpecifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1089(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSPoolingFunction.init(rawValue:UInt32)", { BNNSPoolingFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSPoolingFunction)
    } else {
        try обработать("Accelerate.BNNSPoolingFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSPoolingFunction.rawValue(BNNSPoolingFunction)", { $0.rawValue } as @Sendable (BNNSPoolingFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSPoolingFunction.rawValue(BNNSPoolingFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1092(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSQuantizerFunction.init(rawValue:UInt32)", { BNNSQuantizerFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSQuantizerFunction)
    } else {
        try обработать("Accelerate.BNNSQuantizerFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSQuantizerFunction.rawValue(BNNSQuantizerFunction)", { $0.rawValue } as @Sendable (BNNSQuantizerFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSQuantizerFunction.rawValue(BNNSQuantizerFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1095(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSRandomGeneratorMethod.init(rawValue:UInt32)", { BNNSRandomGeneratorMethod(rawValue: $0) } as @Sendable (UInt32) -> BNNSRandomGeneratorMethod)
    } else {
        try обработать("Accelerate.BNNSRandomGeneratorMethod.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSRandomGeneratorMethod.rawValue(BNNSRandomGeneratorMethod)", { $0.rawValue } as @Sendable (BNNSRandomGeneratorMethod) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSRandomGeneratorMethod.rawValue(BNNSRandomGeneratorMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1098(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSReduceFunction.init(rawValue:UInt32)", { BNNSReduceFunction(rawValue: $0) } as @Sendable (UInt32) -> BNNSReduceFunction)
    } else {
        try обработать("Accelerate.BNNSReduceFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSReduceFunction.rawValue(BNNSReduceFunction)", { $0.rawValue } as @Sendable (BNNSReduceFunction) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSReduceFunction.rawValue(BNNSReduceFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1101(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSRelationalOperator.init(rawValue:UInt32)", { BNNSRelationalOperator(rawValue: $0) } as @Sendable (UInt32) -> BNNSRelationalOperator)
    } else {
        try обработать("Accelerate.BNNSRelationalOperator.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSRelationalOperator.rawValue(BNNSRelationalOperator)", { $0.rawValue } as @Sendable (BNNSRelationalOperator) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSRelationalOperator.rawValue(BNNSRelationalOperator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1104(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSShuffleType.init(rawValue:UInt32)", { BNNSShuffleType(rawValue: $0) } as @Sendable (UInt32) -> BNNSShuffleType)
    } else {
        try обработать("Accelerate.BNNSShuffleType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSShuffleType.rawValue(BNNSShuffleType)", { $0.rawValue } as @Sendable (BNNSShuffleType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSShuffleType.rawValue(BNNSShuffleType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1107(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSSparsityType.init(rawValue:UInt32)", { BNNSSparsityType(rawValue: $0) } as @Sendable (UInt32) -> BNNSSparsityType)
    } else {
        try обработать("Accelerate.BNNSSparsityType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSSparsityType.rawValue(BNNSSparsityType)", { $0.rawValue } as @Sendable (BNNSSparsityType) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSSparsityType.rawValue(BNNSSparsityType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1110(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSTargetSystem.init(rawValue:UInt32)", { BNNSTargetSystem(rawValue: $0) } as @Sendable (UInt32) -> BNNSTargetSystem)
    } else {
        try обработать("Accelerate.BNNSTargetSystem.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.BNNSTargetSystem.rawValue(BNNSTargetSystem)", { $0.rawValue } as @Sendable (BNNSTargetSystem) -> UInt32)
    } else {
        try обработать("Accelerate.BNNSTargetSystem.rawValue(BNNSTargetSystem)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1113(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_DIAG.init(rawValue:UInt32)", { CBLAS_DIAG(rawValue: $0) } as @Sendable (UInt32) -> CBLAS_DIAG)
    } else {
        try обработать("Accelerate.CBLAS_DIAG.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_DIAG.rawValue(CBLAS_DIAG)", { $0.rawValue } as @Sendable (CBLAS_DIAG) -> UInt32)
    } else {
        try обработать("Accelerate.CBLAS_DIAG.rawValue(CBLAS_DIAG)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1116(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_ORDER.init(rawValue:UInt32)", { CBLAS_ORDER(rawValue: $0) } as @Sendable (UInt32) -> CBLAS_ORDER)
    } else {
        try обработать("Accelerate.CBLAS_ORDER.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_ORDER.rawValue(CBLAS_ORDER)", { $0.rawValue } as @Sendable (CBLAS_ORDER) -> UInt32)
    } else {
        try обработать("Accelerate.CBLAS_ORDER.rawValue(CBLAS_ORDER)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1119(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_SIDE.init(rawValue:UInt32)", { CBLAS_SIDE(rawValue: $0) } as @Sendable (UInt32) -> CBLAS_SIDE)
    } else {
        try обработать("Accelerate.CBLAS_SIDE.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_SIDE.rawValue(CBLAS_SIDE)", { $0.rawValue } as @Sendable (CBLAS_SIDE) -> UInt32)
    } else {
        try обработать("Accelerate.CBLAS_SIDE.rawValue(CBLAS_SIDE)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1122(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_TRANSPOSE.init(rawValue:UInt32)", { CBLAS_TRANSPOSE(rawValue: $0) } as @Sendable (UInt32) -> CBLAS_TRANSPOSE)
    } else {
        try обработать("Accelerate.CBLAS_TRANSPOSE.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_TRANSPOSE.rawValue(CBLAS_TRANSPOSE)", { $0.rawValue } as @Sendable (CBLAS_TRANSPOSE) -> UInt32)
    } else {
        try обработать("Accelerate.CBLAS_TRANSPOSE.rawValue(CBLAS_TRANSPOSE)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1125(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_UPLO.init(rawValue:UInt32)", { CBLAS_UPLO(rawValue: $0) } as @Sendable (UInt32) -> CBLAS_UPLO)
    } else {
        try обработать("Accelerate.CBLAS_UPLO.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.CBLAS_UPLO.rawValue(CBLAS_UPLO)", { $0.rawValue } as @Sendable (CBLAS_UPLO) -> UInt32)
    } else {
        try обработать("Accelerate.CBLAS_UPLO.rawValue(CBLAS_UPLO)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1128(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseControl_t.init(rawValue:UInt32)", { SparseControl_t(rawValue: $0) } as @Sendable (UInt32) -> SparseControl_t)
    } else {
        try обработать("Accelerate.SparseControl_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseControl_t.rawValue(SparseControl_t)", { $0.rawValue } as @Sendable (SparseControl_t) -> UInt32)
    } else {
        try обработать("Accelerate.SparseControl_t.rawValue(SparseControl_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1131(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseFactorization_t.init(rawValue:UInt8)", { SparseFactorization_t(rawValue: $0) } as @Sendable (UInt8) -> SparseFactorization_t)
    } else {
        try обработать("Accelerate.SparseFactorization_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseFactorization_t.rawValue(SparseFactorization_t)", { $0.rawValue } as @Sendable (SparseFactorization_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseFactorization_t.rawValue(SparseFactorization_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1134(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseGMRESVariant_t.init(rawValue:UInt8)", { SparseGMRESVariant_t(rawValue: $0) } as @Sendable (UInt8) -> SparseGMRESVariant_t)
    } else {
        try обработать("Accelerate.SparseGMRESVariant_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseGMRESVariant_t.rawValue(SparseGMRESVariant_t)", { $0.rawValue } as @Sendable (SparseGMRESVariant_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseGMRESVariant_t.rawValue(SparseGMRESVariant_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1137(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseIterativeStatus_t.init(rawValue:Int32)", { SparseIterativeStatus_t(rawValue: $0) } as @Sendable (Int32) -> SparseIterativeStatus_t)
    } else {
        try обработать("Accelerate.SparseIterativeStatus_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseIterativeStatus_t.rawValue(SparseIterativeStatus_t)", { $0.rawValue } as @Sendable (SparseIterativeStatus_t) -> Int32)
    } else {
        try обработать("Accelerate.SparseIterativeStatus_t.rawValue(SparseIterativeStatus_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1140(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseKind_t.init(rawValue:UInt32)", { SparseKind_t(rawValue: $0) } as @Sendable (UInt32) -> SparseKind_t)
    } else {
        try обработать("Accelerate.SparseKind_t.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseKind_t.rawValue(SparseKind_t)", { $0.rawValue } as @Sendable (SparseKind_t) -> UInt32)
    } else {
        try обработать("Accelerate.SparseKind_t.rawValue(SparseKind_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1143(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseLSMRConvergenceTest_t.init(rawValue:Int32)", { SparseLSMRConvergenceTest_t(rawValue: $0) } as @Sendable (Int32) -> SparseLSMRConvergenceTest_t)
    } else {
        try обработать("Accelerate.SparseLSMRConvergenceTest_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseLSMRConvergenceTest_t.rawValue(SparseLSMRConvergenceTest_t)", { $0.rawValue } as @Sendable (SparseLSMRConvergenceTest_t) -> Int32)
    } else {
        try обработать("Accelerate.SparseLSMRConvergenceTest_t.rawValue(SparseLSMRConvergenceTest_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1146(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseOrder_t.init(rawValue:UInt8)", { SparseOrder_t(rawValue: $0) } as @Sendable (UInt8) -> SparseOrder_t)
    } else {
        try обработать("Accelerate.SparseOrder_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseOrder_t.rawValue(SparseOrder_t)", { $0.rawValue } as @Sendable (SparseOrder_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseOrder_t.rawValue(SparseOrder_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1149(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparsePreconditioner_t.init(rawValue:Int32)", { SparsePreconditioner_t(rawValue: $0) } as @Sendable (Int32) -> SparsePreconditioner_t)
    } else {
        try обработать("Accelerate.SparsePreconditioner_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparsePreconditioner_t.rawValue(SparsePreconditioner_t)", { $0.rawValue } as @Sendable (SparsePreconditioner_t) -> Int32)
    } else {
        try обработать("Accelerate.SparsePreconditioner_t.rawValue(SparsePreconditioner_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1152(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseScaling_t.init(rawValue:UInt8)", { SparseScaling_t(rawValue: $0) } as @Sendable (UInt8) -> SparseScaling_t)
    } else {
        try обработать("Accelerate.SparseScaling_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseScaling_t.rawValue(SparseScaling_t)", { $0.rawValue } as @Sendable (SparseScaling_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseScaling_t.rawValue(SparseScaling_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1155(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseStatus_t.init(rawValue:Int32)", { SparseStatus_t(rawValue: $0) } as @Sendable (Int32) -> SparseStatus_t)
    } else {
        try обработать("Accelerate.SparseStatus_t.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseStatus_t.rawValue(SparseStatus_t)", { $0.rawValue } as @Sendable (SparseStatus_t) -> Int32)
    } else {
        try обработать("Accelerate.SparseStatus_t.rawValue(SparseStatus_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1158(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseSubfactor_t.init(rawValue:UInt8)", { SparseSubfactor_t(rawValue: $0) } as @Sendable (UInt8) -> SparseSubfactor_t)
    } else {
        try обработать("Accelerate.SparseSubfactor_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseSubfactor_t.rawValue(SparseSubfactor_t)", { $0.rawValue } as @Sendable (SparseSubfactor_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseSubfactor_t.rawValue(SparseSubfactor_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1161(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseTriangle_t.init(rawValue:UInt8)", { SparseTriangle_t(rawValue: $0) } as @Sendable (UInt8) -> SparseTriangle_t)
    } else {
        try обработать("Accelerate.SparseTriangle_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseTriangle_t.rawValue(SparseTriangle_t)", { $0.rawValue } as @Sendable (SparseTriangle_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseTriangle_t.rawValue(SparseTriangle_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1164(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseUpdate_t.init(rawValue:UInt8)", { SparseUpdate_t(rawValue: $0) } as @Sendable (UInt8) -> SparseUpdate_t)
    } else {
        try обработать("Accelerate.SparseUpdate_t.init(rawValue:UInt8)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.SparseUpdate_t.rawValue(SparseUpdate_t)", { $0.rawValue } as @Sendable (SparseUpdate_t) -> UInt8)
    } else {
        try обработать("Accelerate.SparseUpdate_t.rawValue(SparseUpdate_t)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1167(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.quadrature_integrator.init(rawValue:UInt32)", { quadrature_integrator(rawValue: $0) } as @Sendable (UInt32) -> quadrature_integrator)
    } else {
        try обработать("Accelerate.quadrature_integrator.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.quadrature_integrator.rawValue(quadrature_integrator)", { $0.rawValue } as @Sendable (quadrature_integrator) -> UInt32)
    } else {
        try обработать("Accelerate.quadrature_integrator.rawValue(quadrature_integrator)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1170(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.quadrature_status.init(rawValue:Int32)", { quadrature_status(rawValue: $0) } as @Sendable (Int32) -> quadrature_status)
    } else {
        try обработать("Accelerate.quadrature_status.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.quadrature_status.rawValue(quadrature_status)", { $0.rawValue } as @Sendable (quadrature_status) -> Int32)
    } else {
        try обработать("Accelerate.quadrature_status.rawValue(quadrature_status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1173(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.sparse_matrix_property.init(rawValue:UInt32)", { sparse_matrix_property(rawValue: $0) } as @Sendable (UInt32) -> sparse_matrix_property)
    } else {
        try обработать("Accelerate.sparse_matrix_property.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.sparse_matrix_property.rawValue(sparse_matrix_property)", { $0.rawValue } as @Sendable (sparse_matrix_property) -> UInt32)
    } else {
        try обработать("Accelerate.sparse_matrix_property.rawValue(sparse_matrix_property)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1176(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.sparse_norm.init(rawValue:UInt32)", { sparse_norm(rawValue: $0) } as @Sendable (UInt32) -> sparse_norm)
    } else {
        try обработать("Accelerate.sparse_norm.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.sparse_norm.rawValue(sparse_norm)", { $0.rawValue } as @Sendable (sparse_norm) -> UInt32)
    } else {
        try обработать("Accelerate.sparse_norm.rawValue(sparse_norm)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1179(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.sparse_status.init(rawValue:Int32)", { sparse_status(rawValue: $0) } as @Sendable (Int32) -> sparse_status)
    } else {
        try обработать("Accelerate.sparse_status.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.sparse_status.rawValue(sparse_status)", { $0.rawValue } as @Sendable (sparse_status) -> Int32)
    } else {
        try обработать("Accelerate.sparse_status.rawValue(sparse_status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1182(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP.SortOrder.ascending()", { vDSP.SortOrder.ascending } as @MainActor @Sendable () -> vDSP.SortOrder)
    } else {
        try обработать("Accelerate.vDSP.SortOrder.ascending()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP.SortOrder.rawValue(vDSP.SortOrder)", { $0.rawValue } as @MainActor @Sendable (vDSP.SortOrder) -> Int32)
    } else {
        try обработать("Accelerate.vDSP.SortOrder.rawValue(vDSP.SortOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1185(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP.SortOrder.init(rawValue:Int32)", { vDSP.SortOrder(rawValue: $0) } as @MainActor @Sendable (Int32) -> vDSP.SortOrder?)
    } else {
        try обработать("Accelerate.vDSP.SortOrder.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP.SortOrder.rawValue(vDSP.SortOrder)", { $0.rawValue } as @MainActor @Sendable (vDSP.SortOrder) -> Int32)
    } else {
        try обработать("Accelerate.vDSP.SortOrder.rawValue(vDSP.SortOrder)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1188(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.II()", { vDSP_DCT_Type.II } as @Sendable () -> vDSP_DCT_Type)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.II()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)", { $0.rawValue } as @Sendable (vDSP_DCT_Type) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1191(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.init(rawValue:Int32)", { vDSP_DCT_Type(rawValue: $0) } as @Sendable (Int32) -> vDSP_DCT_Type?)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)", { $0.rawValue } as @Sendable (vDSP_DCT_Type) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DCT_Type.rawValue(vDSP_DCT_Type)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1194(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.FORWARD()", { vDSP_DFT_Direction.FORWARD } as @Sendable () -> vDSP_DFT_Direction)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.FORWARD()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)", { $0.rawValue } as @Sendable (vDSP_DFT_Direction) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1197(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.init(rawValue:Int32)", { vDSP_DFT_Direction(rawValue: $0) } as @Sendable (Int32) -> vDSP_DFT_Direction?)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)", { $0.rawValue } as @Sendable (vDSP_DFT_Direction) -> Int32)
    } else {
        try обработать("Accelerate.vDSP_DFT_Direction.rawValue(vDSP_DFT_Direction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1200(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Error.bufferSizeMismatch()", { vImage.Error.bufferSizeMismatch } as @Sendable () -> vImage.Error)
    } else {
        try обработать("Accelerate.vImage.Error.bufferSizeMismatch()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Error.rawValue(vImage.Error)", { $0.rawValue } as @Sendable (vImage.Error) -> Int)
    } else {
        try обработать("Accelerate.vImage.Error.rawValue(vImage.Error)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1203(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Error.init(rawValue:Int)", { vImage.Error(rawValue: $0) } as @Sendable (Int) -> vImage.Error?)
    } else {
        try обработать("Accelerate.vImage.Error.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Error.rawValue(vImage.Error)", { $0.rawValue } as @Sendable (vImage.Error) -> Int)
    } else {
        try обработать("Accelerate.vImage.Error.rawValue(vImage.Error)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1206(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.FloodFillConnectivity.edges()", { vImage.FloodFillConnectivity.edges } as @MainActor @Sendable () -> vImage.FloodFillConnectivity)
    } else {
        try обработать("Accelerate.vImage.FloodFillConnectivity.edges()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.FloodFillConnectivity.rawValue(vImage.FloodFillConnectivity)", { $0.rawValue } as @MainActor @Sendable (vImage.FloodFillConnectivity) -> Int32)
    } else {
        try обработать("Accelerate.vImage.FloodFillConnectivity.rawValue(vImage.FloodFillConnectivity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1209(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.FloodFillConnectivity.init(rawValue:Int32)", { vImage.FloodFillConnectivity(rawValue: $0) } as @MainActor @Sendable (Int32) -> vImage.FloodFillConnectivity?)
    } else {
        try обработать("Accelerate.vImage.FloodFillConnectivity.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.FloodFillConnectivity.rawValue(vImage.FloodFillConnectivity)", { $0.rawValue } as @MainActor @Sendable (vImage.FloodFillConnectivity) -> Int32)
    } else {
        try обработать("Accelerate.vImage.FloodFillConnectivity.rawValue(vImage.FloodFillConnectivity)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1212(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Options.backgroundColorFill()", { vImage.Options.backgroundColorFill } as @MainActor @Sendable () -> vImage.Options)
    } else {
        try обработать("Accelerate.vImage.Options.backgroundColorFill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Options.rawValue(vImage.Options)", { $0.rawValue } as @MainActor @Sendable (vImage.Options) -> vImage_Flags)
    } else {
        try обработать("Accelerate.vImage.Options.rawValue(vImage.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1215(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Options.init(rawValue:vImage_Flags)", { vImage.Options(rawValue: $0) } as @MainActor @Sendable (vImage_Flags) -> vImage.Options)
    } else {
        try обработать("Accelerate.vImage.Options.init(rawValue:vImage_Flags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage.Options.rawValue(vImage.Options)", { $0.rawValue } as @MainActor @Sendable (vImage.Options) -> vImage_Flags)
    } else {
        try обработать("Accelerate.vImage.Options.rawValue(vImage.Options)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1218(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImageARGBType.init(rawValue:UInt32)", { vImageARGBType(rawValue: $0) } as @Sendable (UInt32) -> vImageARGBType)
    } else {
        try обработать("Accelerate.vImageARGBType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImageARGBType.rawValue(vImageARGBType)", { $0.rawValue } as @Sendable (vImageARGBType) -> UInt32)
    } else {
        try обработать("Accelerate.vImageARGBType.rawValue(vImageARGBType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1221(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImageMDTableUsageHint.init(rawValue:UInt32)", { vImageMDTableUsageHint(rawValue: $0) } as @Sendable (UInt32) -> vImageMDTableUsageHint)
    } else {
        try обработать("Accelerate.vImageMDTableUsageHint.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImageMDTableUsageHint.rawValue(vImageMDTableUsageHint)", { $0.rawValue } as @Sendable (vImageMDTableUsageHint) -> UInt32)
    } else {
        try обработать("Accelerate.vImageMDTableUsageHint.rawValue(vImageMDTableUsageHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1224(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImageYpCbCrType.init(rawValue:UInt32)", { vImageYpCbCrType(rawValue: $0) } as @Sendable (UInt32) -> vImageYpCbCrType)
    } else {
        try обработать("Accelerate.vImageYpCbCrType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImageYpCbCrType.rawValue(vImageYpCbCrType)", { $0.rawValue } as @Sendable (vImageYpCbCrType) -> UInt32)
    } else {
        try обработать("Accelerate.vImageYpCbCrType.rawValue(vImageYpCbCrType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть1227(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage_InterpolationMethod.init(rawValue:UInt32)", { vImage_InterpolationMethod(rawValue: $0) } as @Sendable (UInt32) -> vImage_InterpolationMethod)
    } else {
        try обработать("Accelerate.vImage_InterpolationMethod.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Accelerate.vImage_InterpolationMethod.rawValue(vImage_InterpolationMethod)", { $0.rawValue } as @Sendable (vImage_InterpolationMethod) -> UInt32)
    } else {
        try обработать("Accelerate.vImage_InterpolationMethod.rawValue(vImage_InterpolationMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
