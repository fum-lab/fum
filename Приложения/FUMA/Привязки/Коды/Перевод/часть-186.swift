// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import VideoToolbox
@MainActor func часть16401(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTCompressionSessionOptionFlags.beginFinalPass()", { VTCompressionSessionOptionFlags.beginFinalPass } as @Sendable () -> VTCompressionSessionOptionFlags)
    } else {
        try обработать("VideoToolbox.VTCompressionSessionOptionFlags.beginFinalPass()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTCompressionSessionOptionFlags.rawValue(VTCompressionSessionOptionFlags)", { $0.rawValue } as @Sendable (VTCompressionSessionOptionFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTCompressionSessionOptionFlags.rawValue(VTCompressionSessionOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16404(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTCompressionSessionOptionFlags.init(rawValue:UInt32)", { VTCompressionSessionOptionFlags(rawValue: $0) } as @Sendable (UInt32) -> VTCompressionSessionOptionFlags)
    } else {
        try обработать("VideoToolbox.VTCompressionSessionOptionFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTCompressionSessionOptionFlags.rawValue(VTCompressionSessionOptionFlags)", { $0.rawValue } as @Sendable (VTCompressionSessionOptionFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTCompressionSessionOptionFlags.rawValue(VTCompressionSessionOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16407(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTDecodeFrameFlags.init(rawValue:UInt32)", { VTDecodeFrameFlags(rawValue: $0) } as @Sendable (UInt32) -> VTDecodeFrameFlags)
    } else {
        try обработать("VideoToolbox.VTDecodeFrameFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTDecodeFrameFlags.rawValue(VTDecodeFrameFlags)", { $0.rawValue } as @Sendable (VTDecodeFrameFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTDecodeFrameFlags.rawValue(VTDecodeFrameFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16410(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTDecodeInfoFlags.asynchronous()", { VTDecodeInfoFlags.asynchronous } as @Sendable () -> VTDecodeInfoFlags)
    } else {
        try обработать("VideoToolbox.VTDecodeInfoFlags.asynchronous()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTDecodeInfoFlags.rawValue(VTDecodeInfoFlags)", { $0.rawValue } as @Sendable (VTDecodeInfoFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTDecodeInfoFlags.rawValue(VTDecodeInfoFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16413(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTDecodeInfoFlags.init(rawValue:UInt32)", { VTDecodeInfoFlags(rawValue: $0) } as @Sendable (UInt32) -> VTDecodeInfoFlags)
    } else {
        try обработать("VideoToolbox.VTDecodeInfoFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTDecodeInfoFlags.rawValue(VTDecodeInfoFlags)", { $0.rawValue } as @Sendable (VTDecodeInfoFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTDecodeInfoFlags.rawValue(VTDecodeInfoFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16416(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTEncodeInfoFlags.asynchronous()", { VTEncodeInfoFlags.asynchronous } as @Sendable () -> VTEncodeInfoFlags)
    } else {
        try обработать("VideoToolbox.VTEncodeInfoFlags.asynchronous()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTEncodeInfoFlags.rawValue(VTEncodeInfoFlags)", { $0.rawValue } as @Sendable (VTEncodeInfoFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTEncodeInfoFlags.rawValue(VTEncodeInfoFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16419(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTEncodeInfoFlags.init(rawValue:UInt32)", { VTEncodeInfoFlags(rawValue: $0) } as @Sendable (UInt32) -> VTEncodeInfoFlags)
    } else {
        try обработать("VideoToolbox.VTEncodeInfoFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTEncodeInfoFlags.rawValue(VTEncodeInfoFlags)", { $0.rawValue } as @Sendable (VTEncodeInfoFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTEncodeInfoFlags.rawValue(VTEncodeInfoFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16422(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameProcessorError.Code.assetDownloadFailed()", { VTFrameProcessorError.Code.assetDownloadFailed } as @Sendable () -> VTFrameProcessorError.Code)
    } else {
        try обработать("VideoToolbox.VTFrameProcessorError.Code.assetDownloadFailed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameProcessorError.Code.rawValue(VTFrameProcessorError.Code)", { $0.rawValue } as @Sendable (VTFrameProcessorError.Code) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameProcessorError.Code.rawValue(VTFrameProcessorError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16425(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameProcessorError.Code.init(rawValue:Int)", { VTFrameProcessorError.Code(rawValue: $0) } as @Sendable (Int) -> VTFrameProcessorError.Code?)
    } else {
        try обработать("VideoToolbox.VTFrameProcessorError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameProcessorError.Code.rawValue(VTFrameProcessorError.Code)", { $0.rawValue } as @Sendable (VTFrameProcessorError.Code) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameProcessorError.Code.rawValue(VTFrameProcessorError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16428(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.normal()", { VTFrameRateConversionConfiguration.QualityPrioritization.normal } as @Sendable () -> VTFrameRateConversionConfiguration.QualityPrioritization)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.normal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.rawValue(VTFrameRateConversionConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.rawValue(VTFrameRateConversionConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16431(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.init(rawValue:Int)", { VTFrameRateConversionConfiguration.QualityPrioritization(rawValue: $0) } as @Sendable (Int) -> VTFrameRateConversionConfiguration.QualityPrioritization?)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.rawValue(VTFrameRateConversionConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.QualityPrioritization.rawValue(VTFrameRateConversionConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16434(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.Revision.revision1()", { VTFrameRateConversionConfiguration.Revision.revision1 } as @Sendable () -> VTFrameRateConversionConfiguration.Revision)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.Revision.revision1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.Revision.rawValue(VTFrameRateConversionConfiguration.Revision)", { $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.Revision.rawValue(VTFrameRateConversionConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16437(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.Revision.init(rawValue:Int)", { VTFrameRateConversionConfiguration.Revision(rawValue: $0) } as @Sendable (Int) -> VTFrameRateConversionConfiguration.Revision?)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.Revision.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionConfiguration.Revision.rawValue(VTFrameRateConversionConfiguration.Revision)", { $0.rawValue } as @Sendable (VTFrameRateConversionConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionConfiguration.Revision.rawValue(VTFrameRateConversionConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16440(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.random()", { VTFrameRateConversionParameters.SubmissionMode.random } as @Sendable () -> VTFrameRateConversionParameters.SubmissionMode)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.random()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.rawValue(VTFrameRateConversionParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTFrameRateConversionParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.rawValue(VTFrameRateConversionParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16443(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.init(rawValue:Int)", { VTFrameRateConversionParameters.SubmissionMode(rawValue: $0) } as @Sendable (Int) -> VTFrameRateConversionParameters.SubmissionMode?)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.rawValue(VTFrameRateConversionParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTFrameRateConversionParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTFrameRateConversionParameters.SubmissionMode.rawValue(VTFrameRateConversionParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16446(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.dolbyVision()", { VTHDRPerFrameMetadataGenerationSession.HDRFormat.dolbyVision } as @Sendable () -> VTHDRPerFrameMetadataGenerationSession.HDRFormat)
    } else {
        try обработать("VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.dolbyVision()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.rawValue(VTHDRPerFrameMetadataGenerationSession.HDRFormat)", { $0.rawValue } as @Sendable (VTHDRPerFrameMetadataGenerationSession.HDRFormat) -> Int)
    } else {
        try обработать("VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.rawValue(VTHDRPerFrameMetadataGenerationSession.HDRFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16449(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.init(rawValue:Int)", { VTHDRPerFrameMetadataGenerationSession.HDRFormat(rawValue: $0) } as @Sendable (Int) -> VTHDRPerFrameMetadataGenerationSession.HDRFormat?)
    } else {
        try обработать("VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.rawValue(VTHDRPerFrameMetadataGenerationSession.HDRFormat)", { $0.rawValue } as @Sendable (VTHDRPerFrameMetadataGenerationSession.HDRFormat) -> Int)
    } else {
        try обработать("VideoToolbox.VTHDRPerFrameMetadataGenerationSession.HDRFormat.rawValue(VTHDRPerFrameMetadataGenerationSession.HDRFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16452(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.normal()", { VTMotionBlurConfiguration.QualityPrioritization.normal } as @Sendable () -> VTMotionBlurConfiguration.QualityPrioritization)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.normal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.rawValue(VTMotionBlurConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTMotionBlurConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.rawValue(VTMotionBlurConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16455(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.init(rawValue:Int)", { VTMotionBlurConfiguration.QualityPrioritization(rawValue: $0) } as @Sendable (Int) -> VTMotionBlurConfiguration.QualityPrioritization?)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.rawValue(VTMotionBlurConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTMotionBlurConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.QualityPrioritization.rawValue(VTMotionBlurConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16458(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.Revision.revision1()", { VTMotionBlurConfiguration.Revision.revision1 } as @Sendable () -> VTMotionBlurConfiguration.Revision)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.Revision.revision1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.Revision.rawValue(VTMotionBlurConfiguration.Revision)", { $0.rawValue } as @Sendable (VTMotionBlurConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.Revision.rawValue(VTMotionBlurConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16461(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.Revision.init(rawValue:Int)", { VTMotionBlurConfiguration.Revision(rawValue: $0) } as @Sendable (Int) -> VTMotionBlurConfiguration.Revision?)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.Revision.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurConfiguration.Revision.rawValue(VTMotionBlurConfiguration.Revision)", { $0.rawValue } as @Sendable (VTMotionBlurConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionBlurConfiguration.Revision.rawValue(VTMotionBlurConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16464(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurParameters.SubmissionMode.random()", { VTMotionBlurParameters.SubmissionMode.random } as @Sendable () -> VTMotionBlurParameters.SubmissionMode)
    } else {
        try обработать("VideoToolbox.VTMotionBlurParameters.SubmissionMode.random()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurParameters.SubmissionMode.rawValue(VTMotionBlurParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTMotionBlurParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionBlurParameters.SubmissionMode.rawValue(VTMotionBlurParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16467(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurParameters.SubmissionMode.init(rawValue:Int)", { VTMotionBlurParameters.SubmissionMode(rawValue: $0) } as @Sendable (Int) -> VTMotionBlurParameters.SubmissionMode?)
    } else {
        try обработать("VideoToolbox.VTMotionBlurParameters.SubmissionMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionBlurParameters.SubmissionMode.rawValue(VTMotionBlurParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTMotionBlurParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionBlurParameters.SubmissionMode.rawValue(VTMotionBlurParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16470(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.BlockSize.blockSize16x16()", { VTMotionEstimationSession.BlockSize.blockSize16x16 } as @Sendable () -> VTMotionEstimationSession.BlockSize)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.BlockSize.blockSize16x16()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.BlockSize.rawValue(VTMotionEstimationSession.BlockSize)", { $0.rawValue } as @Sendable (VTMotionEstimationSession.BlockSize) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.BlockSize.rawValue(VTMotionEstimationSession.BlockSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16473(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.BlockSize.init(rawValue:Int)", { VTMotionEstimationSession.BlockSize(rawValue: $0) } as @Sendable (Int) -> VTMotionEstimationSession.BlockSize?)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.BlockSize.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.BlockSize.rawValue(VTMotionEstimationSession.BlockSize)", { $0.rawValue } as @Sendable (VTMotionEstimationSession.BlockSize) -> Int)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.BlockSize.rawValue(VTMotionEstimationSession.BlockSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16476(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.FrameFlags.currentBufferWillBeNextReferenceBuffer()", { VTMotionEstimationSession.FrameFlags.currentBufferWillBeNextReferenceBuffer } as @Sendable () -> VTMotionEstimationSession.FrameFlags)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.FrameFlags.currentBufferWillBeNextReferenceBuffer()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.FrameFlags.rawValue(VTMotionEstimationSession.FrameFlags)", { $0.rawValue } as @Sendable (VTMotionEstimationSession.FrameFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.FrameFlags.rawValue(VTMotionEstimationSession.FrameFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16479(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.FrameFlags.init(rawValue:UInt32)", { VTMotionEstimationSession.FrameFlags(rawValue: $0) } as @Sendable (UInt32) -> VTMotionEstimationSession.FrameFlags)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.FrameFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTMotionEstimationSession.FrameFlags.rawValue(VTMotionEstimationSession.FrameFlags)", { $0.rawValue } as @Sendable (VTMotionEstimationSession.FrameFlags) -> UInt32)
    } else {
        try обработать("VideoToolbox.VTMotionEstimationSession.FrameFlags.rawValue(VTMotionEstimationSession.FrameFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16482(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.normal()", { VTOpticalFlowConfiguration.QualityPrioritization.normal } as @Sendable () -> VTOpticalFlowConfiguration.QualityPrioritization)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.normal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.rawValue(VTOpticalFlowConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.rawValue(VTOpticalFlowConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16485(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.init(rawValue:Int)", { VTOpticalFlowConfiguration.QualityPrioritization(rawValue: $0) } as @Sendable (Int) -> VTOpticalFlowConfiguration.QualityPrioritization?)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.rawValue(VTOpticalFlowConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.QualityPrioritization.rawValue(VTOpticalFlowConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16488(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.Revision.revision1()", { VTOpticalFlowConfiguration.Revision.revision1 } as @Sendable () -> VTOpticalFlowConfiguration.Revision)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.Revision.revision1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.Revision.rawValue(VTOpticalFlowConfiguration.Revision)", { $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.Revision.rawValue(VTOpticalFlowConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16491(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.Revision.init(rawValue:Int)", { VTOpticalFlowConfiguration.Revision(rawValue: $0) } as @Sendable (Int) -> VTOpticalFlowConfiguration.Revision?)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.Revision.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowConfiguration.Revision.rawValue(VTOpticalFlowConfiguration.Revision)", { $0.rawValue } as @Sendable (VTOpticalFlowConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowConfiguration.Revision.rawValue(VTOpticalFlowConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16494(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowParameters.SubmissionMode.random()", { VTOpticalFlowParameters.SubmissionMode.random } as @Sendable () -> VTOpticalFlowParameters.SubmissionMode)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowParameters.SubmissionMode.random()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowParameters.SubmissionMode.rawValue(VTOpticalFlowParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTOpticalFlowParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowParameters.SubmissionMode.rawValue(VTOpticalFlowParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16497(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowParameters.SubmissionMode.init(rawValue:Int)", { VTOpticalFlowParameters.SubmissionMode(rawValue: $0) } as @Sendable (Int) -> VTOpticalFlowParameters.SubmissionMode?)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowParameters.SubmissionMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTOpticalFlowParameters.SubmissionMode.rawValue(VTOpticalFlowParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTOpticalFlowParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTOpticalFlowParameters.SubmissionMode.rawValue(VTOpticalFlowParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16500(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.image()", { VTSuperResolutionScalerConfiguration.InputType.image } as @Sendable () -> VTSuperResolutionScalerConfiguration.InputType)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.image()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.rawValue(VTSuperResolutionScalerConfiguration.InputType)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.InputType) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.rawValue(VTSuperResolutionScalerConfiguration.InputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16503(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.init(rawValue:Int)", { VTSuperResolutionScalerConfiguration.InputType(rawValue: $0) } as @Sendable (Int) -> VTSuperResolutionScalerConfiguration.InputType?)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.rawValue(VTSuperResolutionScalerConfiguration.InputType)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.InputType) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.InputType.rawValue(VTSuperResolutionScalerConfiguration.InputType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16506(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.downloadRequired()", { VTSuperResolutionScalerConfiguration.ModelStatus.downloadRequired } as @Sendable () -> VTSuperResolutionScalerConfiguration.ModelStatus)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.downloadRequired()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.rawValue(VTSuperResolutionScalerConfiguration.ModelStatus)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.ModelStatus) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.rawValue(VTSuperResolutionScalerConfiguration.ModelStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16509(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.init(rawValue:Int)", { VTSuperResolutionScalerConfiguration.ModelStatus(rawValue: $0) } as @Sendable (Int) -> VTSuperResolutionScalerConfiguration.ModelStatus?)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.rawValue(VTSuperResolutionScalerConfiguration.ModelStatus)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.ModelStatus) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.ModelStatus.rawValue(VTSuperResolutionScalerConfiguration.ModelStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16512(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.normal()", { VTSuperResolutionScalerConfiguration.QualityPrioritization.normal } as @Sendable () -> VTSuperResolutionScalerConfiguration.QualityPrioritization)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.normal()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.rawValue(VTSuperResolutionScalerConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.rawValue(VTSuperResolutionScalerConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16515(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.init(rawValue:Int)", { VTSuperResolutionScalerConfiguration.QualityPrioritization(rawValue: $0) } as @Sendable (Int) -> VTSuperResolutionScalerConfiguration.QualityPrioritization?)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.rawValue(VTSuperResolutionScalerConfiguration.QualityPrioritization)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.QualityPrioritization) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.QualityPrioritization.rawValue(VTSuperResolutionScalerConfiguration.QualityPrioritization)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16518(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.revision1()", { VTSuperResolutionScalerConfiguration.Revision.revision1 } as @Sendable () -> VTSuperResolutionScalerConfiguration.Revision)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.revision1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.rawValue(VTSuperResolutionScalerConfiguration.Revision)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.rawValue(VTSuperResolutionScalerConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16521(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.init(rawValue:Int)", { VTSuperResolutionScalerConfiguration.Revision(rawValue: $0) } as @Sendable (Int) -> VTSuperResolutionScalerConfiguration.Revision?)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.rawValue(VTSuperResolutionScalerConfiguration.Revision)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerConfiguration.Revision) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerConfiguration.Revision.rawValue(VTSuperResolutionScalerConfiguration.Revision)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16524(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.random()", { VTSuperResolutionScalerParameters.SubmissionMode.random } as @Sendable () -> VTSuperResolutionScalerParameters.SubmissionMode)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.random()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.rawValue(VTSuperResolutionScalerParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.rawValue(VTSuperResolutionScalerParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16527(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.init(rawValue:Int)", { VTSuperResolutionScalerParameters.SubmissionMode(rawValue: $0) } as @Sendable (Int) -> VTSuperResolutionScalerParameters.SubmissionMode?)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.rawValue(VTSuperResolutionScalerParameters.SubmissionMode)", { $0.rawValue } as @Sendable (VTSuperResolutionScalerParameters.SubmissionMode) -> Int)
    } else {
        try обработать("VideoToolbox.VTSuperResolutionScalerParameters.SubmissionMode.rawValue(VTSuperResolutionScalerParameters.SubmissionMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
