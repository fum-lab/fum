// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import BackgroundAssets
import Foundation
@MainActor func часть3582(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.AssetPack.Status.downloadAvailable()", { AssetPack.Status.downloadAvailable } as @Sendable () -> AssetPack.Status)
    } else {
        try обработать("BackgroundAssets.AssetPack.Status.downloadAvailable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.AssetPack.Status.rawValue(AssetPack.Status)", { $0.rawValue } as @Sendable (AssetPack.Status) -> Int)
    } else {
        try обработать("BackgroundAssets.AssetPack.Status.rawValue(AssetPack.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3585(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.AssetPack.Status.init(rawValue:Int)", { AssetPack.Status(rawValue: $0) } as @Sendable (Int) -> AssetPack.Status)
    } else {
        try обработать("BackgroundAssets.AssetPack.Status.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.AssetPack.Status.rawValue(AssetPack.Status)", { $0.rawValue } as @Sendable (AssetPack.Status) -> Int)
    } else {
        try обработать("BackgroundAssets.AssetPack.Status.rawValue(AssetPack.Status)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3588(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAContentRequest.install()", { BAContentRequest.install } as @Sendable () -> BAContentRequest)
    } else {
        try обработать("BackgroundAssets.BAContentRequest.install()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAContentRequest.rawValue(BAContentRequest)", { $0.rawValue } as @Sendable (BAContentRequest) -> Int)
    } else {
        try обработать("BackgroundAssets.BAContentRequest.rawValue(BAContentRequest)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3591(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAContentRequest.init(rawValue:Int)", { BAContentRequest(rawValue: $0) } as @Sendable (Int) -> BAContentRequest?)
    } else {
        try обработать("BackgroundAssets.BAContentRequest.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAContentRequest.rawValue(BAContentRequest)", { $0.rawValue } as @Sendable (BAContentRequest) -> Int)
    } else {
        try обработать("BackgroundAssets.BAContentRequest.rawValue(BAContentRequest)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3594(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.Priority.default()", { BADownload.Priority.default } as @Sendable () -> BADownload.Priority)
    } else {
        try обработать("BackgroundAssets.BADownload.Priority.default()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.Priority.rawValue(BADownload.Priority)", { $0.rawValue } as @Sendable (BADownload.Priority) -> Int)
    } else {
        try обработать("BackgroundAssets.BADownload.Priority.rawValue(BADownload.Priority)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3597(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.Priority.init(rawValue:Int)", { BADownload.Priority(rawValue: $0) } as @Sendable (Int) -> BADownload.Priority)
    } else {
        try обработать("BackgroundAssets.BADownload.Priority.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.Priority.rawValue(BADownload.Priority)", { $0.rawValue } as @Sendable (BADownload.Priority) -> Int)
    } else {
        try обработать("BackgroundAssets.BADownload.Priority.rawValue(BADownload.Priority)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3600(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.State.created()", { BADownload.State.created } as @Sendable () -> BADownload.State)
    } else {
        try обработать("BackgroundAssets.BADownload.State.created()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.State.rawValue(BADownload.State)", { $0.rawValue } as @Sendable (BADownload.State) -> Int)
    } else {
        try обработать("BackgroundAssets.BADownload.State.rawValue(BADownload.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3603(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.State.init(rawValue:Int)", { BADownload.State(rawValue: $0) } as @Sendable (Int) -> BADownload.State?)
    } else {
        try обработать("BackgroundAssets.BADownload.State.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BADownload.State.rawValue(BADownload.State)", { $0.rawValue } as @Sendable (BADownload.State) -> Int)
    } else {
        try обработать("BackgroundAssets.BADownload.State.rawValue(BADownload.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3606(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAErrorCode.callFromExtensionNotAllowed()", { BAErrorCode.callFromExtensionNotAllowed } as @Sendable () -> BAErrorCode)
    } else {
        try обработать("BackgroundAssets.BAErrorCode.callFromExtensionNotAllowed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAErrorCode.rawValue(BAErrorCode)", { $0.rawValue } as @Sendable (BAErrorCode) -> Int)
    } else {
        try обработать("BackgroundAssets.BAErrorCode.rawValue(BAErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3609(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAErrorCode.init(rawValue:Int)", { BAErrorCode(rawValue: $0) } as @Sendable (Int) -> BAErrorCode?)
    } else {
        try обработать("BackgroundAssets.BAErrorCode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.BAErrorCode.rawValue(BAErrorCode)", { $0.rawValue } as @Sendable (BAErrorCode) -> Int)
    } else {
        try обработать("BackgroundAssets.BAErrorCode.rawValue(BAErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3612(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.SizeCalculationMethod.allocated()", { SizeCalculationMethod.allocated } as @Sendable () -> SizeCalculationMethod)
    } else {
        try обработать("BackgroundAssets.SizeCalculationMethod.allocated()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.SizeCalculationMethod.rawValue(SizeCalculationMethod)", { $0.rawValue } as @Sendable (SizeCalculationMethod) -> Int)
    } else {
        try обработать("BackgroundAssets.SizeCalculationMethod.rawValue(SizeCalculationMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3615(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.SizeCalculationMethod.init(rawValue:Int)", { SizeCalculationMethod(rawValue: $0) } as @Sendable (Int) -> SizeCalculationMethod?)
    } else {
        try обработать("BackgroundAssets.SizeCalculationMethod.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "BackgroundAssets.SizeCalculationMethod.rawValue(SizeCalculationMethod)", { $0.rawValue } as @Sendable (SizeCalculationMethod) -> Int)
    } else {
        try обработать("BackgroundAssets.SizeCalculationMethod.rawValue(SizeCalculationMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
