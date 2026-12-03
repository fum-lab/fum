// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import ApplicationServices
import CoreFoundation
import Foundation

@MainActor func примерApplicationServices(_ значения: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    значения["ApplicationServices.ATSFontFilterSelector.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ATSFontFilterSelector(rawValue: n).rawValue }
    значения["ApplicationServices.ATSFontNotifyAction.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ATSFontNotifyAction(rawValue: n).rawValue }
    значения["ApplicationServices.ATSFontNotifyOption.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ATSFontNotifyOption(rawValue: n).rawValue }
    значения["ApplicationServices.ATSFontQueryMessageID.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in ATSFontQueryMessageID(rawValue: n).rawValue }
    значения["ApplicationServices.AXCopyMultipleAttributeOptions.init(rawValue:UInt32)"] = String(AXCopyMultipleAttributeOptions.stopOnError.rawValue as UInt32)
    значения["ApplicationServices.AXError.init(rawValue:Int32)"] = String(AXError.actionUnsupported.rawValue as Int32)
    значения["ApplicationServices.AXMenuItemModifiers.init(rawValue:UInt32)"] = String(AXMenuItemModifiers.control.rawValue as UInt32)
    значения["ApplicationServices.AXPriority.init(rawValue:CoreFoundation.CFIndex)"] = String(AXPriority.high.rawValue as Int)
    значения["ApplicationServices.AXUnderlineStyle.init(rawValue:UInt32)"] = String(AXUnderlineStyle.double.rawValue as UInt32)
    значения["ApplicationServices.AXValueType.init(rawValue:UInt32)"] = String(AXValueType.axError.rawValue as UInt32)
    значения["ApplicationServices.CMFloatBitmapFlags.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in CMFloatBitmapFlags(rawValue: n).rawValue }
    значения["ApplicationServices.PMDataFormat.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in PMDataFormat(rawValue: n).rawValue }
    значения["ApplicationServices.PMPageToPaperMappingType.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in PMPageToPaperMappingType(rawValue: n).rawValue }
}
