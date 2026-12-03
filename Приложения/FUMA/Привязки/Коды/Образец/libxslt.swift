// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import libxslt

@MainActor func примерlibxslt(_ числа: inout [String: String]) {
    числа["libxslt.xsltDebugStatusCodes.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltDebugStatusCodes(rawValue: n).rawValue }
    числа["libxslt.xsltDebugTraceCodes.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in xsltDebugTraceCodes(rawValue: n).rawValue }
    числа["libxslt.xsltLoadType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltLoadType(rawValue: n).rawValue }
    числа["libxslt.xsltOutputType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltOutputType(rawValue: n).rawValue }
    числа["libxslt.xsltSecurityOption.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltSecurityOption(rawValue: n).rawValue }
    числа["libxslt.xsltStyleType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltStyleType(rawValue: n).rawValue }
    числа["libxslt.xsltTransformState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in xsltTransformState(rawValue: n).rawValue }
}
