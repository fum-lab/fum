// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SensitiveContentAnalysis

@MainActor func примерSensitiveContentAnalysis(_ значения: inout [String: String]) {
    значения["SensitiveContentAnalysis.SCSensitivityAnalysis.ContentType.init(rawValue:String)"] = String(SCSensitivityAnalysis.ContentType.goreOrViolence.rawValue as String)
    значения["SensitiveContentAnalysis.SCSensitivityAnalysisPolicy.init(rawValue:Int)"] = String(SCSensitivityAnalysisPolicy.descriptiveInterventions.rawValue as Int)
}
