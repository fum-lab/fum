// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ApplicationServices
import Foundation

@MainActor func примерApplicationServices(_ числа: inout [String: String]) {
    числа["ApplicationServices.AXCopyMultipleAttributeOptions.init(rawValue:UInt32)"] = String(AXCopyMultipleAttributeOptions.stopOnError.rawValue as UInt32)
    числа["ApplicationServices.AXError.init(rawValue:Int32)"] = String(AXError.actionUnsupported.rawValue as Int32)
    числа["ApplicationServices.AXMenuItemModifiers.init(rawValue:UInt32)"] = String(AXMenuItemModifiers.control.rawValue as UInt32)
    числа["ApplicationServices.AXUnderlineStyle.init(rawValue:UInt32)"] = String(AXUnderlineStyle.double.rawValue as UInt32)
    числа["ApplicationServices.AXValueType.init(rawValue:UInt32)"] = String(AXValueType.axError.rawValue as UInt32)
}
