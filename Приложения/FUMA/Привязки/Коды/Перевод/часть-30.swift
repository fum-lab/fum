// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreFoundation
import Foundation
@MainActor func часть3786(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CFRunLoopRunResult.finished()", { CFRunLoopRunResult.finished } as @Sendable () -> CFRunLoopRunResult)
    } else {
        try обработать("CoreFoundation.CFRunLoopRunResult.finished()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CFRunLoopRunResult.rawValue(CFRunLoopRunResult)", { $0.rawValue } as @Sendable (CFRunLoopRunResult) -> Int32)
    } else {
        try обработать("CoreFoundation.CFRunLoopRunResult.rawValue(CFRunLoopRunResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3789(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CFRunLoopRunResult.init(rawValue:Int32)", { CFRunLoopRunResult(rawValue: $0) } as @Sendable (Int32) -> CFRunLoopRunResult?)
    } else {
        try обработать("CoreFoundation.CFRunLoopRunResult.init(rawValue:Int32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CFRunLoopRunResult.rawValue(CFRunLoopRunResult)", { $0.rawValue } as @Sendable (CFRunLoopRunResult) -> Int32)
    } else {
        try обработать("CoreFoundation.CFRunLoopRunResult.rawValue(CFRunLoopRunResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3792(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CGRectEdge.maxXEdge()", { CGRectEdge.maxXEdge } as @Sendable () -> CGRectEdge)
    } else {
        try обработать("CoreFoundation.CGRectEdge.maxXEdge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CGRectEdge.rawValue(CGRectEdge)", { $0.rawValue } as @Sendable (CGRectEdge) -> UInt32)
    } else {
        try обработать("CoreFoundation.CGRectEdge.rawValue(CGRectEdge)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть3795(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CGRectEdge.init(rawValue:UInt32)", { CGRectEdge(rawValue: $0) } as @Sendable (UInt32) -> CGRectEdge?)
    } else {
        try обработать("CoreFoundation.CGRectEdge.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreFoundation.CGRectEdge.rawValue(CGRectEdge)", { $0.rawValue } as @Sendable (CGRectEdge) -> UInt32)
    } else {
        try обработать("CoreFoundation.CGRectEdge.rawValue(CGRectEdge)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
