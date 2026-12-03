// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreVideo
import Foundation
@MainActor func часть5907(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVAttachmentMode.shouldNotPropagate()", { CVAttachmentMode.shouldNotPropagate } as @Sendable () -> CVAttachmentMode)
    } else {
        try обработать("CoreVideo.CVAttachmentMode.shouldNotPropagate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVAttachmentMode.rawValue(CVAttachmentMode)", { $0.rawValue } as @Sendable (CVAttachmentMode) -> UInt32)
    } else {
        try обработать("CoreVideo.CVAttachmentMode.rawValue(CVAttachmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5910(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVAttachmentMode.init(rawValue:UInt32)", { CVAttachmentMode(rawValue: $0) } as @Sendable (UInt32) -> CVAttachmentMode?)
    } else {
        try обработать("CoreVideo.CVAttachmentMode.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVAttachmentMode.rawValue(CVAttachmentMode)", { $0.rawValue } as @Sendable (CVAttachmentMode) -> UInt32)
    } else {
        try обработать("CoreVideo.CVAttachmentMode.rawValue(CVAttachmentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5913(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVError.allocationFailed()", { CVError.allocationFailed } as @Sendable () -> CVError)
    } else {
        try обработать("CoreVideo.CVError.allocationFailed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVError.rawValue(CVError)", { $0.rawValue } as @Sendable (CVError) -> CVReturn)
    } else {
        try обработать("CoreVideo.CVError.rawValue(CVError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5916(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVError.init(rawValue:CVReturn)", { CVError(rawValue: $0) } as @Sendable (CVReturn) -> CVError?)
    } else {
        try обработать("CoreVideo.CVError.init(rawValue:CVReturn)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVError.rawValue(CVError)", { $0.rawValue } as @Sendable (CVError) -> CVReturn)
    } else {
        try обработать("CoreVideo.CVError.rawValue(CVError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5919(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferLockFlags.readOnly()", { CVPixelBufferLockFlags.readOnly } as @Sendable () -> CVPixelBufferLockFlags)
    } else {
        try обработать("CoreVideo.CVPixelBufferLockFlags.readOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferLockFlags.rawValue(CVPixelBufferLockFlags)", { $0.rawValue } as @Sendable (CVPixelBufferLockFlags) -> UInt64)
    } else {
        try обработать("CoreVideo.CVPixelBufferLockFlags.rawValue(CVPixelBufferLockFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5922(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferLockFlags.init(rawValue:CVOptionFlags)", { CVPixelBufferLockFlags(rawValue: $0) } as @Sendable (CVOptionFlags) -> CVPixelBufferLockFlags)
    } else {
        try обработать("CoreVideo.CVPixelBufferLockFlags.init(rawValue:CVOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferLockFlags.rawValue(CVPixelBufferLockFlags)", { $0.rawValue } as @Sendable (CVPixelBufferLockFlags) -> UInt64)
    } else {
        try обработать("CoreVideo.CVPixelBufferLockFlags.rawValue(CVPixelBufferLockFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5925(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferPoolFlushFlags.excessBuffers()", { CVPixelBufferPoolFlushFlags.excessBuffers } as @Sendable () -> CVPixelBufferPoolFlushFlags)
    } else {
        try обработать("CoreVideo.CVPixelBufferPoolFlushFlags.excessBuffers()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferPoolFlushFlags.rawValue(CVPixelBufferPoolFlushFlags)", { $0.rawValue } as @Sendable (CVPixelBufferPoolFlushFlags) -> UInt64)
    } else {
        try обработать("CoreVideo.CVPixelBufferPoolFlushFlags.rawValue(CVPixelBufferPoolFlushFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5928(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferPoolFlushFlags.init(rawValue:CVOptionFlags)", { CVPixelBufferPoolFlushFlags(rawValue: $0) } as @Sendable (CVOptionFlags) -> CVPixelBufferPoolFlushFlags)
    } else {
        try обработать("CoreVideo.CVPixelBufferPoolFlushFlags.init(rawValue:CVOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelBufferPoolFlushFlags.rawValue(CVPixelBufferPoolFlushFlags)", { $0.rawValue } as @Sendable (CVPixelBufferPoolFlushFlags) -> UInt64)
    } else {
        try обработать("CoreVideo.CVPixelBufferPoolFlushFlags.rawValue(CVPixelBufferPoolFlushFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5931(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Compatibility.cgBitmapContext()", { CVPixelFormatDescription.Compatibility.cgBitmapContext } as @Sendable () -> CVPixelFormatDescription.Compatibility)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Compatibility.cgBitmapContext()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Compatibility.rawValue(CVPixelFormatDescription.Compatibility)", { $0.rawValue } as @Sendable (CVPixelFormatDescription.Compatibility) -> Int)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Compatibility.rawValue(CVPixelFormatDescription.Compatibility)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5934(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Compatibility.init(rawValue:Int)", { CVPixelFormatDescription.Compatibility(rawValue: $0) } as @Sendable (Int) -> CVPixelFormatDescription.Compatibility)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Compatibility.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Compatibility.rawValue(CVPixelFormatDescription.Compatibility)", { $0.rawValue } as @Sendable (CVPixelFormatDescription.Compatibility) -> Int)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Compatibility.rawValue(CVPixelFormatDescription.Compatibility)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5937(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Components.alpha()", { CVPixelFormatDescription.Components.alpha } as @Sendable () -> CVPixelFormatDescription.Components)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Components.alpha()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Components.rawValue(CVPixelFormatDescription.Components)", { $0.rawValue } as @Sendable (CVPixelFormatDescription.Components) -> Int)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Components.rawValue(CVPixelFormatDescription.Components)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5940(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Components.init(rawValue:Int)", { CVPixelFormatDescription.Components(rawValue: $0) } as @Sendable (Int) -> CVPixelFormatDescription.Components)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Components.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatDescription.Components.rawValue(CVPixelFormatDescription.Components)", { $0.rawValue } as @Sendable (CVPixelFormatDescription.Components) -> Int)
    } else {
        try обработать("CoreVideo.CVPixelFormatDescription.Components.rawValue(CVPixelFormatDescription.Components)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5943(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatType.init(rawValue:OSType)", { CVPixelFormatType(rawValue: $0) } as @Sendable (OSType) -> CVPixelFormatType)
    } else {
        try обработать("CoreVideo.CVPixelFormatType.init(rawValue:OSType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVPixelFormatType.rawValue(CVPixelFormatType)", { $0.rawValue } as @Sendable (CVPixelFormatType) -> OSType)
    } else {
        try обработать("CoreVideo.CVPixelFormatType.rawValue(CVPixelFormatType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5946(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeFlags.running()", { CVSMPTETimeFlags.running } as @Sendable () -> CVSMPTETimeFlags)
    } else {
        try обработать("CoreVideo.CVSMPTETimeFlags.running()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeFlags.rawValue(CVSMPTETimeFlags)", { $0.rawValue } as @Sendable (CVSMPTETimeFlags) -> UInt32)
    } else {
        try обработать("CoreVideo.CVSMPTETimeFlags.rawValue(CVSMPTETimeFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5949(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeFlags.init(rawValue:UInt32)", { CVSMPTETimeFlags(rawValue: $0) } as @Sendable (UInt32) -> CVSMPTETimeFlags)
    } else {
        try обработать("CoreVideo.CVSMPTETimeFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeFlags.rawValue(CVSMPTETimeFlags)", { $0.rawValue } as @Sendable (CVSMPTETimeFlags) -> UInt32)
    } else {
        try обработать("CoreVideo.CVSMPTETimeFlags.rawValue(CVSMPTETimeFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5952(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeType.type24()", { CVSMPTETimeType.type24 } as @Sendable () -> CVSMPTETimeType)
    } else {
        try обработать("CoreVideo.CVSMPTETimeType.type24()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeType.rawValue(CVSMPTETimeType)", { $0.rawValue } as @Sendable (CVSMPTETimeType) -> UInt32)
    } else {
        try обработать("CoreVideo.CVSMPTETimeType.rawValue(CVSMPTETimeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5955(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeType.init(rawValue:UInt32)", { CVSMPTETimeType(rawValue: $0) } as @Sendable (UInt32) -> CVSMPTETimeType?)
    } else {
        try обработать("CoreVideo.CVSMPTETimeType.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSMPTETimeType.rawValue(CVSMPTETimeType)", { $0.rawValue } as @Sendable (CVSMPTETimeType) -> UInt32)
    } else {
        try обработать("CoreVideo.CVSMPTETimeType.rawValue(CVSMPTETimeType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5958(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSenselArrayPattern.bayerBGGR()", { CVSenselArrayPattern.bayerBGGR } as @Sendable () -> CVSenselArrayPattern)
    } else {
        try обработать("CoreVideo.CVSenselArrayPattern.bayerBGGR()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSenselArrayPattern.rawValue(CVSenselArrayPattern)", { $0.rawValue } as @Sendable (CVSenselArrayPattern) -> Int)
    } else {
        try обработать("CoreVideo.CVSenselArrayPattern.rawValue(CVSenselArrayPattern)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5961(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSenselArrayPattern.init(rawValue:Int)", { CVSenselArrayPattern(rawValue: $0) } as @Sendable (Int) -> CVSenselArrayPattern?)
    } else {
        try обработать("CoreVideo.CVSenselArrayPattern.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVSenselArrayPattern.rawValue(CVSenselArrayPattern)", { $0.rawValue } as @Sendable (CVSenselArrayPattern) -> Int)
    } else {
        try обработать("CoreVideo.CVSenselArrayPattern.rawValue(CVSenselArrayPattern)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5964(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeFlags.isIndefinite()", { CVTimeFlags.isIndefinite } as @Sendable () -> CVTimeFlags)
    } else {
        try обработать("CoreVideo.CVTimeFlags.isIndefinite()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeFlags.rawValue(CVTimeFlags)", { $0.rawValue } as @Sendable (CVTimeFlags) -> Int32)
    } else {
        try обработать("CoreVideo.CVTimeFlags.rawValue(CVTimeFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5967(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeFlags.init(rawValue:Int32)", { CVTimeFlags(rawValue: $0) } as @Sendable (Int32) -> CVTimeFlags)
    } else {
        try обработать("CoreVideo.CVTimeFlags.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeFlags.rawValue(CVTimeFlags)", { $0.rawValue } as @Sendable (CVTimeFlags) -> Int32)
    } else {
        try обработать("CoreVideo.CVTimeFlags.rawValue(CVTimeFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5970(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeStampFlags.bottomField()", { CVTimeStampFlags.bottomField } as @Sendable () -> CVTimeStampFlags)
    } else {
        try обработать("CoreVideo.CVTimeStampFlags.bottomField()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeStampFlags.rawValue(CVTimeStampFlags)", { $0.rawValue } as @Sendable (CVTimeStampFlags) -> UInt64)
    } else {
        try обработать("CoreVideo.CVTimeStampFlags.rawValue(CVTimeStampFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5973(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeStampFlags.init(rawValue:UInt64)", { CVTimeStampFlags(rawValue: $0) } as @Sendable (UInt64) -> CVTimeStampFlags)
    } else {
        try обработать("CoreVideo.CVTimeStampFlags.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreVideo.CVTimeStampFlags.rawValue(CVTimeStampFlags)", { $0.rawValue } as @Sendable (CVTimeStampFlags) -> UInt64)
    } else {
        try обработать("CoreVideo.CVTimeStampFlags.rawValue(CVTimeStampFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
