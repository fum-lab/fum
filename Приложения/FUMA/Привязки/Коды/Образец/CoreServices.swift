// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreServices
import Foundation

@MainActor func примерCoreServices(_ значения: inout [String: String]) {
    значения["CoreServices.MDLabelDomain.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MDLabelDomain(rawValue: n).rawValue }
    значения["CoreServices.MDQueryOptionFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MDQueryOptionFlags(rawValue: n).rawValue }
    значения["CoreServices.MDQuerySortOptionFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in MDQuerySortOptionFlags(rawValue: n).rawValue }
    значения["CoreServices.SKDocumentIndexState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SKDocumentIndexState(rawValue: n).rawValue }
    значения["CoreServices.SKIndexType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SKIndexType(rawValue: n).rawValue }
    значения["CoreServices.SKSearchType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in SKSearchType(rawValue: n).rawValue }
}
