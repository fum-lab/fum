// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import PencilKit
@MainActor func часть16473(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.latest()", { PKContentVersion.latest } as @Sendable () -> PKContentVersion)
    } else {
        try обработать("PencilKit.PKContentVersion.latest()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.rawValue(PKContentVersion)", { $0.rawValue } as @Sendable (PKContentVersion) -> Int)
    } else {
        try обработать("PencilKit.PKContentVersion.rawValue(PKContentVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16476(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.init(rawValue:Int)", { PKContentVersion(rawValue: $0) } as @Sendable (Int) -> PKContentVersion?)
    } else {
        try обработать("PencilKit.PKContentVersion.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKContentVersion.rawValue(PKContentVersion)", { $0.rawValue } as @Sendable (PKContentVersion) -> Int)
    } else {
        try обработать("PencilKit.PKContentVersion.rawValue(PKContentVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16479(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKInkingTool.InkType.crayon()", { PKInkingTool.InkType.crayon } as @MainActor @Sendable () -> PKInkingTool.InkType)
    } else {
        try обработать("PencilKit.PKInkingTool.InkType.crayon()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKInkingTool.InkType.rawValue(PKInkingTool.InkType)", { $0.rawValue } as @MainActor @Sendable (PKInkingTool.InkType) -> String)
    } else {
        try обработать("PencilKit.PKInkingTool.InkType.rawValue(PKInkingTool.InkType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16482(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKInkingTool.InkType.init(rawValue:String)", { PKInkingTool.InkType(rawValue: $0) } as @MainActor @Sendable (String) -> PKInkingTool.InkType?)
    } else {
        try обработать("PencilKit.PKInkingTool.InkType.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "PencilKit.PKInkingTool.InkType.rawValue(PKInkingTool.InkType)", { $0.rawValue } as @MainActor @Sendable (PKInkingTool.InkType) -> String)
    } else {
        try обработать("PencilKit.PKInkingTool.InkType.rawValue(PKInkingTool.InkType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
