// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import JavaScriptCore

@MainActor func примерJavaScriptCore(_ значения: inout [String: String]) {
    значения["JavaScriptCore.JSRelationCondition.init(rawValue:UInt32)"] = String(JSRelationCondition.equal.rawValue as UInt32)
    значения["JavaScriptCore.JSType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in JSType(rawValue: n).rawValue }
    значения["JavaScriptCore.JSTypedArrayType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in JSTypedArrayType(rawValue: n).rawValue }
}
