// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreServices
import Foundation

@MainActor func примерCoreServices(_ числа: inout [String: String]) {
    числа["CoreServices.MDLabelDomain.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MDLabelDomain(rawValue: n).rawValue }
    числа["CoreServices.MDQueryOptionFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MDQueryOptionFlags(rawValue: n).rawValue }
    числа["CoreServices.MDQuerySortOptionFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MDQuerySortOptionFlags(rawValue: n).rawValue }
    числа["CoreServices.SKDocumentIndexState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SKDocumentIndexState(rawValue: n).rawValue }
    числа["CoreServices.SKIndexType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SKIndexType(rawValue: n).rawValue }
    числа["CoreServices.SKSearchType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SKSearchType(rawValue: n).rawValue }
}
