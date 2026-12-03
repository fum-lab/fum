// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import FSKit
import Foundation
@MainActor func часть7866(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSBlockmapFlags.read()", { FSBlockmapFlags.read } as @Sendable () -> FSBlockmapFlags)
    } else {
        try обработать("FSKit.FSBlockmapFlags.read()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSBlockmapFlags.rawValue(FSBlockmapFlags)", { $0.rawValue } as @Sendable (FSBlockmapFlags) -> UInt)
    } else {
        try обработать("FSKit.FSBlockmapFlags.rawValue(FSBlockmapFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7869(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSBlockmapFlags.init(rawValue:UInt)", { FSBlockmapFlags(rawValue: $0) } as @Sendable (UInt) -> FSBlockmapFlags)
    } else {
        try обработать("FSKit.FSBlockmapFlags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSBlockmapFlags.rawValue(FSBlockmapFlags)", { $0.rawValue } as @Sendable (FSBlockmapFlags) -> UInt)
    } else {
        try обработать("FSKit.FSBlockmapFlags.rawValue(FSBlockmapFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7872(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSCompleteIOFlags.read()", { FSCompleteIOFlags.read } as @Sendable () -> FSCompleteIOFlags)
    } else {
        try обработать("FSKit.FSCompleteIOFlags.read()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSCompleteIOFlags.rawValue(FSCompleteIOFlags)", { $0.rawValue } as @Sendable (FSCompleteIOFlags) -> UInt)
    } else {
        try обработать("FSKit.FSCompleteIOFlags.rawValue(FSCompleteIOFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7875(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSCompleteIOFlags.init(rawValue:UInt)", { FSCompleteIOFlags(rawValue: $0) } as @Sendable (UInt) -> FSCompleteIOFlags)
    } else {
        try обработать("FSKit.FSCompleteIOFlags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSCompleteIOFlags.rawValue(FSCompleteIOFlags)", { $0.rawValue } as @Sendable (FSCompleteIOFlags) -> UInt)
    } else {
        try обработать("FSKit.FSCompleteIOFlags.rawValue(FSCompleteIOFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7878(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSContainerState.active()", { FSContainerState.active } as @Sendable () -> FSContainerState)
    } else {
        try обработать("FSKit.FSContainerState.active()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSContainerState.rawValue(FSContainerState)", { $0.rawValue } as @Sendable (FSContainerState) -> Int)
    } else {
        try обработать("FSKit.FSContainerState.rawValue(FSContainerState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7881(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSContainerState.init(rawValue:Int)", { FSContainerState(rawValue: $0) } as @Sendable (Int) -> FSContainerState?)
    } else {
        try обработать("FSKit.FSContainerState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSContainerState.rawValue(FSContainerState)", { $0.rawValue } as @Sendable (FSContainerState) -> Int)
    } else {
        try обработать("FSKit.FSContainerState.rawValue(FSContainerState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7884(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDataCacheError.Code.errorCacheFlushFailed()", { FSDataCacheError.Code.errorCacheFlushFailed } as @Sendable () -> FSDataCacheError.Code)
    } else {
        try обработать("FSKit.FSDataCacheError.Code.errorCacheFlushFailed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDataCacheError.Code.rawValue(FSDataCacheError.Code)", { $0.rawValue } as @Sendable (FSDataCacheError.Code) -> Int)
    } else {
        try обработать("FSKit.FSDataCacheError.Code.rawValue(FSDataCacheError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7887(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDataCacheError.Code.init(rawValue:Int)", { FSDataCacheError.Code(rawValue: $0) } as @Sendable (Int) -> FSDataCacheError.Code?)
    } else {
        try обработать("FSKit.FSDataCacheError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDataCacheError.Code.rawValue(FSDataCacheError.Code)", { $0.rawValue } as @Sendable (FSDataCacheError.Code) -> Int)
    } else {
        try обработать("FSKit.FSDataCacheError.Code.rawValue(FSDataCacheError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7890(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDeactivateOptions.force()", { FSDeactivateOptions.force } as @Sendable () -> FSDeactivateOptions)
    } else {
        try обработать("FSKit.FSDeactivateOptions.force()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDeactivateOptions.rawValue(FSDeactivateOptions)", { $0.rawValue } as @Sendable (FSDeactivateOptions) -> Int)
    } else {
        try обработать("FSKit.FSDeactivateOptions.rawValue(FSDeactivateOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7893(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDeactivateOptions.init(rawValue:Int)", { FSDeactivateOptions(rawValue: $0) } as @Sendable (Int) -> FSDeactivateOptions)
    } else {
        try обработать("FSKit.FSDeactivateOptions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDeactivateOptions.rawValue(FSDeactivateOptions)", { $0.rawValue } as @Sendable (FSDeactivateOptions) -> Int)
    } else {
        try обработать("FSKit.FSDeactivateOptions.rawValue(FSDeactivateOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7896(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryCookie.initial()", { FSDirectoryCookie.initial } as @Sendable () -> FSDirectoryCookie)
    } else {
        try обработать("FSKit.FSDirectoryCookie.initial()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryCookie.rawValue(FSDirectoryCookie)", { $0.rawValue } as @Sendable (FSDirectoryCookie) -> UInt64)
    } else {
        try обработать("FSKit.FSDirectoryCookie.rawValue(FSDirectoryCookie)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7899(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryCookie.init(rawValue:UInt64)", { FSDirectoryCookie(rawValue: $0) } as @Sendable (UInt64) -> FSDirectoryCookie)
    } else {
        try обработать("FSKit.FSDirectoryCookie.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryCookie.rawValue(FSDirectoryCookie)", { $0.rawValue } as @Sendable (FSDirectoryCookie) -> UInt64)
    } else {
        try обработать("FSKit.FSDirectoryCookie.rawValue(FSDirectoryCookie)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7902(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryVerifier.initial()", { FSDirectoryVerifier.initial } as @Sendable () -> FSDirectoryVerifier)
    } else {
        try обработать("FSKit.FSDirectoryVerifier.initial()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryVerifier.rawValue(FSDirectoryVerifier)", { $0.rawValue } as @Sendable (FSDirectoryVerifier) -> UInt64)
    } else {
        try обработать("FSKit.FSDirectoryVerifier.rawValue(FSDirectoryVerifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7905(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryVerifier.init(rawValue:UInt64)", { FSDirectoryVerifier(rawValue: $0) } as @Sendable (UInt64) -> FSDirectoryVerifier)
    } else {
        try обработать("FSKit.FSDirectoryVerifier.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSDirectoryVerifier.rawValue(FSDirectoryVerifier)", { $0.rawValue } as @Sendable (FSDirectoryVerifier) -> UInt64)
    } else {
        try обработать("FSKit.FSDirectoryVerifier.rawValue(FSDirectoryVerifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7908(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSError.Code.invalidDirectoryCookie()", { FSError.Code.invalidDirectoryCookie } as @Sendable () -> FSError.Code)
    } else {
        try обработать("FSKit.FSError.Code.invalidDirectoryCookie()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSError.Code.rawValue(FSError.Code)", { $0.rawValue } as @Sendable (FSError.Code) -> Int)
    } else {
        try обработать("FSKit.FSError.Code.rawValue(FSError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7911(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSError.Code.init(rawValue:Int)", { FSError.Code(rawValue: $0) } as @Sendable (Int) -> FSError.Code?)
    } else {
        try обработать("FSKit.FSError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSError.Code.rawValue(FSError.Code)", { $0.rawValue } as @Sendable (FSError.Code) -> Int)
    } else {
        try обработать("FSKit.FSError.Code.rawValue(FSError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7914(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSExtentType.data()", { FSExtentType.data } as @Sendable () -> FSExtentType)
    } else {
        try обработать("FSKit.FSExtentType.data()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSExtentType.rawValue(FSExtentType)", { $0.rawValue } as @Sendable (FSExtentType) -> Int)
    } else {
        try обработать("FSKit.FSExtentType.rawValue(FSExtentType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7917(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSExtentType.init(rawValue:Int)", { FSExtentType(rawValue: $0) } as @Sendable (Int) -> FSExtentType?)
    } else {
        try обработать("FSKit.FSExtentType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSExtentType.rawValue(FSExtentType)", { $0.rawValue } as @Sendable (FSExtentType) -> Int)
    } else {
        try обработать("FSKit.FSExtentType.rawValue(FSExtentType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7920(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Attribute.accessTime()", { FSItem.Attribute.accessTime } as @Sendable () -> FSItem.Attribute)
    } else {
        try обработать("FSKit.FSItem.Attribute.accessTime()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Attribute.rawValue(FSItem.Attribute)", { $0.rawValue } as @Sendable (FSItem.Attribute) -> Int)
    } else {
        try обработать("FSKit.FSItem.Attribute.rawValue(FSItem.Attribute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7923(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Attribute.init(rawValue:Int)", { FSItem.Attribute(rawValue: $0) } as @Sendable (Int) -> FSItem.Attribute)
    } else {
        try обработать("FSKit.FSItem.Attribute.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Attribute.rawValue(FSItem.Attribute)", { $0.rawValue } as @Sendable (FSItem.Attribute) -> Int)
    } else {
        try обработать("FSKit.FSItem.Attribute.rawValue(FSItem.Attribute)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7926(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Identifier.invalid()", { FSItem.Identifier.invalid } as @Sendable () -> FSItem.Identifier)
    } else {
        try обработать("FSKit.FSItem.Identifier.invalid()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Identifier.rawValue(FSItem.Identifier)", { $0.rawValue } as @Sendable (FSItem.Identifier) -> UInt64)
    } else {
        try обработать("FSKit.FSItem.Identifier.rawValue(FSItem.Identifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7929(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Identifier.init(rawValue:UInt64)", { FSItem.Identifier(rawValue: $0) } as @Sendable (UInt64) -> FSItem.Identifier?)
    } else {
        try обработать("FSKit.FSItem.Identifier.init(rawValue:UInt64)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.Identifier.rawValue(FSItem.Identifier)", { $0.rawValue } as @Sendable (FSItem.Identifier) -> UInt64)
    } else {
        try обработать("FSKit.FSItem.Identifier.rawValue(FSItem.Identifier)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7932(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.ItemType.blockDevice()", { FSItem.ItemType.blockDevice } as @Sendable () -> FSItem.ItemType)
    } else {
        try обработать("FSKit.FSItem.ItemType.blockDevice()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.ItemType.rawValue(FSItem.ItemType)", { $0.rawValue } as @Sendable (FSItem.ItemType) -> Int)
    } else {
        try обработать("FSKit.FSItem.ItemType.rawValue(FSItem.ItemType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7935(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.ItemType.init(rawValue:Int)", { FSItem.ItemType(rawValue: $0) } as @Sendable (Int) -> FSItem.ItemType?)
    } else {
        try обработать("FSKit.FSItem.ItemType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSItem.ItemType.rawValue(FSItem.ItemType)", { $0.rawValue } as @Sendable (FSItem.ItemType) -> Int)
    } else {
        try обработать("FSKit.FSItem.ItemType.rawValue(FSItem.ItemType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7938(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSMatchResult.notRecognized()", { FSMatchResult.notRecognized } as @Sendable () -> FSMatchResult)
    } else {
        try обработать("FSKit.FSMatchResult.notRecognized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSMatchResult.rawValue(FSMatchResult)", { $0.rawValue } as @Sendable (FSMatchResult) -> Int)
    } else {
        try обработать("FSKit.FSMatchResult.rawValue(FSMatchResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7941(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSMatchResult.init(rawValue:Int)", { FSMatchResult(rawValue: $0) } as @Sendable (Int) -> FSMatchResult?)
    } else {
        try обработать("FSKit.FSMatchResult.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSMatchResult.rawValue(FSMatchResult)", { $0.rawValue } as @Sendable (FSMatchResult) -> Int)
    } else {
        try обработать("FSKit.FSMatchResult.rawValue(FSMatchResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7944(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSOperationID.unspecified()", { FSOperationID.unspecified } as @Sendable () -> FSOperationID)
    } else {
        try обработать("FSKit.FSOperationID.unspecified()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSOperationID.rawValue(FSOperationID)", { $0.rawValue } as @Sendable (FSOperationID) -> Int)
    } else {
        try обработать("FSKit.FSOperationID.rawValue(FSOperationID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7947(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSOperationID.init(rawValue:Int)", { FSOperationID(rawValue: $0) } as @Sendable (Int) -> FSOperationID)
    } else {
        try обработать("FSKit.FSOperationID.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSOperationID.rawValue(FSOperationID)", { $0.rawValue } as @Sendable (FSOperationID) -> Int)
    } else {
        try обработать("FSKit.FSOperationID.rawValue(FSOperationID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7950(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSSyncFlags.dWait()", { FSSyncFlags.dWait } as @Sendable () -> FSSyncFlags)
    } else {
        try обработать("FSKit.FSSyncFlags.dWait()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSSyncFlags.rawValue(FSSyncFlags)", { $0.rawValue } as @Sendable (FSSyncFlags) -> Int)
    } else {
        try обработать("FSKit.FSSyncFlags.rawValue(FSSyncFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7953(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSSyncFlags.init(rawValue:Int)", { FSSyncFlags(rawValue: $0) } as @Sendable (Int) -> FSSyncFlags?)
    } else {
        try обработать("FSKit.FSSyncFlags.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSSyncFlags.rawValue(FSSyncFlags)", { $0.rawValue } as @Sendable (FSSyncFlags) -> Int)
    } else {
        try обработать("FSKit.FSSyncFlags.rawValue(FSSyncFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7956(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.AccessMask.addFile()", { FSVolume.AccessMask.addFile } as @Sendable () -> FSVolume.AccessMask)
    } else {
        try обработать("FSKit.FSVolume.AccessMask.addFile()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.AccessMask.rawValue(FSVolume.AccessMask)", { $0.rawValue } as @Sendable (FSVolume.AccessMask) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.AccessMask.rawValue(FSVolume.AccessMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7959(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.AccessMask.init(rawValue:UInt)", { FSVolume.AccessMask(rawValue: $0) } as @Sendable (UInt) -> FSVolume.AccessMask)
    } else {
        try обработать("FSKit.FSVolume.AccessMask.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.AccessMask.rawValue(FSVolume.AccessMask)", { $0.rawValue } as @Sendable (FSVolume.AccessMask) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.AccessMask.rawValue(FSVolume.AccessMask)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7962(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.CaseFormat.insensitive()", { FSVolume.CaseFormat.insensitive } as @Sendable () -> FSVolume.CaseFormat)
    } else {
        try обработать("FSKit.FSVolume.CaseFormat.insensitive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.CaseFormat.rawValue(FSVolume.CaseFormat)", { $0.rawValue } as @Sendable (FSVolume.CaseFormat) -> Int)
    } else {
        try обработать("FSKit.FSVolume.CaseFormat.rawValue(FSVolume.CaseFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7965(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.CaseFormat.init(rawValue:Int)", { FSVolume.CaseFormat(rawValue: $0) } as @Sendable (Int) -> FSVolume.CaseFormat?)
    } else {
        try обработать("FSKit.FSVolume.CaseFormat.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.CaseFormat.rawValue(FSVolume.CaseFormat)", { $0.rawValue } as @Sendable (FSVolume.CaseFormat) -> Int)
    } else {
        try обработать("FSKit.FSVolume.CaseFormat.rawValue(FSVolume.CaseFormat)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7968(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.DataCacheMode.none()", { FSVolume.DataCacheMode.none } as @Sendable () -> FSVolume.DataCacheMode)
    } else {
        try обработать("FSKit.FSVolume.DataCacheMode.none()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.DataCacheMode.rawValue(FSVolume.DataCacheMode)", { $0.rawValue } as @Sendable (FSVolume.DataCacheMode) -> Int)
    } else {
        try обработать("FSKit.FSVolume.DataCacheMode.rawValue(FSVolume.DataCacheMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7971(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.DataCacheMode.init(rawValue:Int)", { FSVolume.DataCacheMode(rawValue: $0) } as @Sendable (Int) -> FSVolume.DataCacheMode?)
    } else {
        try обработать("FSKit.FSVolume.DataCacheMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.DataCacheMode.rawValue(FSVolume.DataCacheMode)", { $0.rawValue } as @Sendable (FSVolume.DataCacheMode) -> Int)
    } else {
        try обработать("FSKit.FSVolume.DataCacheMode.rawValue(FSVolume.DataCacheMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7974(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.ItemDeactivationOptions.always()", { FSVolume.ItemDeactivationOptions.always } as @Sendable () -> FSVolume.ItemDeactivationOptions)
    } else {
        try обработать("FSKit.FSVolume.ItemDeactivationOptions.always()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.ItemDeactivationOptions.rawValue(FSVolume.ItemDeactivationOptions)", { $0.rawValue } as @Sendable (FSVolume.ItemDeactivationOptions) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.ItemDeactivationOptions.rawValue(FSVolume.ItemDeactivationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7977(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.ItemDeactivationOptions.init(rawValue:UInt)", { FSVolume.ItemDeactivationOptions(rawValue: $0) } as @Sendable (UInt) -> FSVolume.ItemDeactivationOptions)
    } else {
        try обработать("FSKit.FSVolume.ItemDeactivationOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.ItemDeactivationOptions.rawValue(FSVolume.ItemDeactivationOptions)", { $0.rawValue } as @Sendable (FSVolume.ItemDeactivationOptions) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.ItemDeactivationOptions.rawValue(FSVolume.ItemDeactivationOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7980(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyAction.invalidate()", { FSVolume.KernelCacheCoherencyAction.invalidate } as @Sendable () -> FSVolume.KernelCacheCoherencyAction)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyAction.invalidate()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyAction.rawValue(FSVolume.KernelCacheCoherencyAction)", { $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyAction) -> Int)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyAction.rawValue(FSVolume.KernelCacheCoherencyAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7983(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyAction.init(rawValue:Int)", { FSVolume.KernelCacheCoherencyAction(rawValue: $0) } as @Sendable (Int) -> FSVolume.KernelCacheCoherencyAction?)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyAction.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyAction.rawValue(FSVolume.KernelCacheCoherencyAction)", { $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyAction) -> Int)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyAction.rawValue(FSVolume.KernelCacheCoherencyAction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7986(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyType.noCache()", { FSVolume.KernelCacheCoherencyType.noCache } as @Sendable () -> FSVolume.KernelCacheCoherencyType)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyType.noCache()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyType.rawValue(FSVolume.KernelCacheCoherencyType)", { $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyType) -> Int)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyType.rawValue(FSVolume.KernelCacheCoherencyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7989(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyType.init(rawValue:Int)", { FSVolume.KernelCacheCoherencyType(rawValue: $0) } as @Sendable (Int) -> FSVolume.KernelCacheCoherencyType?)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.KernelCacheCoherencyType.rawValue(FSVolume.KernelCacheCoherencyType)", { $0.rawValue } as @Sendable (FSVolume.KernelCacheCoherencyType) -> Int)
    } else {
        try обработать("FSKit.FSVolume.KernelCacheCoherencyType.rawValue(FSVolume.KernelCacheCoherencyType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7992(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.MountOptions.readOnly()", { FSVolume.MountOptions.readOnly } as @Sendable () -> FSVolume.MountOptions)
    } else {
        try обработать("FSKit.FSVolume.MountOptions.readOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.MountOptions.rawValue(FSVolume.MountOptions)", { $0.rawValue } as @Sendable (FSVolume.MountOptions) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.MountOptions.rawValue(FSVolume.MountOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7995(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.MountOptions.init(rawValue:UInt)", { FSVolume.MountOptions(rawValue: $0) } as @Sendable (UInt) -> FSVolume.MountOptions)
    } else {
        try обработать("FSKit.FSVolume.MountOptions.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.MountOptions.rawValue(FSVolume.MountOptions)", { $0.rawValue } as @Sendable (FSVolume.MountOptions) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.MountOptions.rawValue(FSVolume.MountOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7998(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.OpenModes.read()", { FSVolume.OpenModes.read } as @Sendable () -> FSVolume.OpenModes)
    } else {
        try обработать("FSKit.FSVolume.OpenModes.read()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.OpenModes.rawValue(FSVolume.OpenModes)", { $0.rawValue } as @Sendable (FSVolume.OpenModes) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.OpenModes.rawValue(FSVolume.OpenModes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8001(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.OpenModes.init(rawValue:UInt)", { FSVolume.OpenModes(rawValue: $0) } as @Sendable (UInt) -> FSVolume.OpenModes)
    } else {
        try обработать("FSKit.FSVolume.OpenModes.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.OpenModes.rawValue(FSVolume.OpenModes)", { $0.rawValue } as @Sendable (FSVolume.OpenModes) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.OpenModes.rawValue(FSVolume.OpenModes)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8004(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.PreallocateFlags.all()", { FSVolume.PreallocateFlags.all } as @Sendable () -> FSVolume.PreallocateFlags)
    } else {
        try обработать("FSKit.FSVolume.PreallocateFlags.all()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.PreallocateFlags.rawValue(FSVolume.PreallocateFlags)", { $0.rawValue } as @Sendable (FSVolume.PreallocateFlags) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.PreallocateFlags.rawValue(FSVolume.PreallocateFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8007(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.PreallocateFlags.init(rawValue:UInt)", { FSVolume.PreallocateFlags(rawValue: $0) } as @Sendable (UInt) -> FSVolume.PreallocateFlags)
    } else {
        try обработать("FSKit.FSVolume.PreallocateFlags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.PreallocateFlags.rawValue(FSVolume.PreallocateFlags)", { $0.rawValue } as @Sendable (FSVolume.PreallocateFlags) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.PreallocateFlags.rawValue(FSVolume.PreallocateFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8010(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.RenameFlags.exclusive()", { FSVolume.RenameFlags.exclusive } as @Sendable () -> FSVolume.RenameFlags)
    } else {
        try обработать("FSKit.FSVolume.RenameFlags.exclusive()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.RenameFlags.rawValue(FSVolume.RenameFlags)", { $0.rawValue } as @Sendable (FSVolume.RenameFlags) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.RenameFlags.rawValue(FSVolume.RenameFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8013(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.RenameFlags.init(rawValue:UInt)", { FSVolume.RenameFlags(rawValue: $0) } as @Sendable (UInt) -> FSVolume.RenameFlags)
    } else {
        try обработать("FSKit.FSVolume.RenameFlags.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.RenameFlags.rawValue(FSVolume.RenameFlags)", { $0.rawValue } as @Sendable (FSVolume.RenameFlags) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.RenameFlags.rawValue(FSVolume.RenameFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8016(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SeekRegion.data()", { FSVolume.SeekRegion.data } as @Sendable () -> FSVolume.SeekRegion)
    } else {
        try обработать("FSKit.FSVolume.SeekRegion.data()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SeekRegion.rawValue(FSVolume.SeekRegion)", { $0.rawValue } as @Sendable (FSVolume.SeekRegion) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.SeekRegion.rawValue(FSVolume.SeekRegion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8019(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SeekRegion.init(rawValue:UInt)", { FSVolume.SeekRegion(rawValue: $0) } as @Sendable (UInt) -> FSVolume.SeekRegion?)
    } else {
        try обработать("FSKit.FSVolume.SeekRegion.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SeekRegion.rawValue(FSVolume.SeekRegion)", { $0.rawValue } as @Sendable (FSVolume.SeekRegion) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.SeekRegion.rawValue(FSVolume.SeekRegion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8022(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SetXattrPolicy.alwaysSet()", { FSVolume.SetXattrPolicy.alwaysSet } as @Sendable () -> FSVolume.SetXattrPolicy)
    } else {
        try обработать("FSKit.FSVolume.SetXattrPolicy.alwaysSet()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SetXattrPolicy.rawValue(FSVolume.SetXattrPolicy)", { $0.rawValue } as @Sendable (FSVolume.SetXattrPolicy) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.SetXattrPolicy.rawValue(FSVolume.SetXattrPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть8025(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SetXattrPolicy.init(rawValue:UInt)", { FSVolume.SetXattrPolicy(rawValue: $0) } as @Sendable (UInt) -> FSVolume.SetXattrPolicy?)
    } else {
        try обработать("FSKit.FSVolume.SetXattrPolicy.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FSKit.FSVolume.SetXattrPolicy.rawValue(FSVolume.SetXattrPolicy)", { $0.rawValue } as @Sendable (FSVolume.SetXattrPolicy) -> UInt)
    } else {
        try обработать("FSKit.FSVolume.SetXattrPolicy.rawValue(FSVolume.SetXattrPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
