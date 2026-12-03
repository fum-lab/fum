// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MetricKit

@MainActor func примерMetricKit(_ значения: inout [String: String]) {
    значения["MetricKit.CrashDiagnostic.TerminationCategory.init(rawValue:String)"] = String(CrashDiagnostic.TerminationCategory.abnormal.rawValue as String)
    значения["MetricKit.CrashDiagnostic.TerminationReason.init(rawValue:String)"] = подобрать { (n: String) -> String? in CrashDiagnostic.TerminationReason(rawValue: n).rawValue }
    значения["MetricKit.LaunchTaskID.init(rawValue:String)"] = подобрать { (n: String) -> String? in LaunchTaskID(rawValue: n).rawValue }
    значения["MetricKit.MetricManager.LaunchTaskError.Reason.init(rawValue:Int)"] = String(MetricManager.LaunchTaskError.Reason.duplicateTask.rawValue as Int)
    значения["MetricKit.StateReportingDomain.init(rawValue:String)"] = подобрать { (n: String) -> String? in StateReportingDomain(rawValue: n).rawValue }
}
