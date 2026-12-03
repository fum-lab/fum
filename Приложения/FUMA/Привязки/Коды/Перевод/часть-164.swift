// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import SensitiveContentAnalysis
@MainActor func часть15660(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.descriptiveInterventions()", { SCSensitivityAnalysisPolicy.descriptiveInterventions } as @Sendable () -> SCSensitivityAnalysisPolicy)
    } else {
        try обработать("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.descriptiveInterventions()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawValue(SCSensitivityAnalysisPolicy)", { $0.rawValue } as @Sendable (SCSensitivityAnalysisPolicy) -> Int)
    } else {
        try обработать("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawValue(SCSensitivityAnalysisPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15663(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.init(rawValue:Int)", { SCSensitivityAnalysisPolicy(rawValue: $0) } as @Sendable (Int) -> SCSensitivityAnalysisPolicy?)
    } else {
        try обработать("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawValue(SCSensitivityAnalysisPolicy)", { $0.rawValue } as @Sendable (SCSensitivityAnalysisPolicy) -> Int)
    } else {
        try обработать("SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.rawValue(SCSensitivityAnalysisPolicy)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
