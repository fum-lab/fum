// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CreateMLComponents
import Foundation

@MainActor func примерCreateMLComponents(_ значения: inout [String: String]) {
    значения["CreateMLComponents.DateFeatures.init(rawValue:Int)"] = String(DateFeatures.day.rawValue as Int)
    значения["CreateMLComponents.JointKey.init(rawValue:String)"] = String(JointKey.indexDIP.rawValue as String)
    значения["CreateMLComponents.MetricsKey.init(rawValue:String)"] = String(MetricsKey.source.rawValue as String)
}
