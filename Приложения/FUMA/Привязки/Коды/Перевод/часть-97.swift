// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import GroupActivities
@MainActor func часть9729(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GroupActivities.BroadcastOptions.mirroredVideo()", { BroadcastOptions.mirroredVideo } as @Sendable () -> BroadcastOptions)
    } else {
        try обработать("GroupActivities.BroadcastOptions.mirroredVideo()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GroupActivities.BroadcastOptions.rawValue(BroadcastOptions)", { $0.rawValue } as @Sendable (BroadcastOptions) -> Int)
    } else {
        try обработать("GroupActivities.BroadcastOptions.rawValue(BroadcastOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9732(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GroupActivities.BroadcastOptions.init(rawValue:Int)", { BroadcastOptions(rawValue: $0) } as @Sendable (Int) -> BroadcastOptions)
    } else {
        try обработать("GroupActivities.BroadcastOptions.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GroupActivities.BroadcastOptions.rawValue(BroadcastOptions)", { $0.rawValue } as @Sendable (BroadcastOptions) -> Int)
    } else {
        try обработать("GroupActivities.BroadcastOptions.rawValue(BroadcastOptions)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
