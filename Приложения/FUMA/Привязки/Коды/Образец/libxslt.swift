// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import libxslt

@MainActor func примерlibxslt(_ значения: inout [String: String]) {
    значения["libxslt.xsltDebugStatusCodes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltDebugStatusCodes(rawValue: n).rawValue }
    значения["libxslt.xsltDebugTraceCodes.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in xsltDebugTraceCodes(rawValue: n).rawValue }
    значения["libxslt.xsltLoadType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltLoadType(rawValue: n).rawValue }
    значения["libxslt.xsltOutputType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltOutputType(rawValue: n).rawValue }
    значения["libxslt.xsltSecurityOption.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltSecurityOption(rawValue: n).rawValue }
    значения["libxslt.xsltStyleType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltStyleType(rawValue: n).rawValue }
    значения["libxslt.xsltTransformState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltTransformState(rawValue: n).rawValue }
}
