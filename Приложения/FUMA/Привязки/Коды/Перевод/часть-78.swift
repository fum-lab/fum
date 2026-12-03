// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import DiskImageKit
import Foundation
@MainActor func часть7512(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DiskImageKit.DiskImage.BlockSize.bytes4096()", { DiskImage.BlockSize.bytes4096 } as @Sendable () -> DiskImage.BlockSize)
    } else {
        try обработать("DiskImageKit.DiskImage.BlockSize.bytes4096()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DiskImageKit.DiskImage.BlockSize.rawValue(DiskImage.BlockSize)", { $0.rawValue } as @Sendable (DiskImage.BlockSize) -> Int)
    } else {
        try обработать("DiskImageKit.DiskImage.BlockSize.rawValue(DiskImage.BlockSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7515(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DiskImageKit.DiskImage.BlockSize.init(rawValue:Int)", { DiskImage.BlockSize(rawValue: $0) } as @Sendable (Int) -> DiskImage.BlockSize?)
    } else {
        try обработать("DiskImageKit.DiskImage.BlockSize.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DiskImageKit.DiskImage.BlockSize.rawValue(DiskImage.BlockSize)", { $0.rawValue } as @Sendable (DiskImage.BlockSize) -> Int)
    } else {
        try обработать("DiskImageKit.DiskImage.BlockSize.rawValue(DiskImage.BlockSize)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
