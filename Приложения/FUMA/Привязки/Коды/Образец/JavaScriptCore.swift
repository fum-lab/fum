// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import JavaScriptCore

@MainActor func примерJavaScriptCore(_ числа: inout [String: String]) {
    числа["JavaScriptCore.JSRelationCondition.init(rawValue:UInt32)"] = String(JSRelationCondition.equal.rawValue as UInt32)
    числа["JavaScriptCore.JSType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in JSType(rawValue: n).rawValue }
    числа["JavaScriptCore.JSTypedArrayType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in JSTypedArrayType(rawValue: n).rawValue }
}
