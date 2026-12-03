// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import FamilyControls
import Foundation
@MainActor func часть6903(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FamilyControls.FamilyControlsError.authenticationMethodUnavailable()", { FamilyControlsError.authenticationMethodUnavailable } as @Sendable () -> FamilyControlsError)
    } else {
        try обработать("FamilyControls.FamilyControlsError.authenticationMethodUnavailable()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FamilyControls.FamilyControlsError.rawValue(FamilyControlsError)", { $0.rawValue } as @Sendable (FamilyControlsError) -> Int)
    } else {
        try обработать("FamilyControls.FamilyControlsError.rawValue(FamilyControlsError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть6906(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FamilyControls.FamilyControlsError.init(rawValue:Int)", { FamilyControlsError(rawValue: $0) } as @Sendable (Int) -> FamilyControlsError?)
    } else {
        try обработать("FamilyControls.FamilyControlsError.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FamilyControls.FamilyControlsError.rawValue(FamilyControlsError)", { $0.rawValue } as @Sendable (FamilyControlsError) -> Int)
    } else {
        try обработать("FamilyControls.FamilyControlsError.rawValue(FamilyControlsError)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
