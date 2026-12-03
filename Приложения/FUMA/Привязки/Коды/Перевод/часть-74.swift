// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import DeclaredAgeRange
import Foundation
@MainActor func часть7446(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeclaredAgeRange.AgeRangeService.ParentalControls.communicationLimits()", { AgeRangeService.ParentalControls.communicationLimits } as @Sendable () -> AgeRangeService.ParentalControls)
    } else {
        try обработать("DeclaredAgeRange.AgeRangeService.ParentalControls.communicationLimits()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeclaredAgeRange.AgeRangeService.ParentalControls.rawValue(AgeRangeService.ParentalControls)", { $0.rawValue } as @Sendable (AgeRangeService.ParentalControls) -> Int)
    } else {
        try обработать("DeclaredAgeRange.AgeRangeService.ParentalControls.rawValue(AgeRangeService.ParentalControls)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть7449(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeclaredAgeRange.AgeRangeService.ParentalControls.init(rawValue:Int)", { AgeRangeService.ParentalControls(rawValue: $0) } as @Sendable (Int) -> AgeRangeService.ParentalControls)
    } else {
        try обработать("DeclaredAgeRange.AgeRangeService.ParentalControls.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DeclaredAgeRange.AgeRangeService.ParentalControls.rawValue(AgeRangeService.ParentalControls)", { $0.rawValue } as @Sendable (AgeRangeService.ParentalControls) -> Int)
    } else {
        try обработать("DeclaredAgeRange.AgeRangeService.ParentalControls.rawValue(AgeRangeService.ParentalControls)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
