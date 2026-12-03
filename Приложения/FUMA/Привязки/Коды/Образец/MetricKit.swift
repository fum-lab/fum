// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MetricKit

@MainActor func примерMetricKit(_ числа: inout [String: String]) {
    числа["MetricKit.MetricManager.LaunchTaskError.Reason.init(rawValue:Int)"] = String(MetricManager.LaunchTaskError.Reason.duplicateTask.rawValue as Int)
}
