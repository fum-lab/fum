// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import QuickLook

@MainActor func примерQuickLook(_ значения: inout [String: String]) {
    значения["QuickLook.QLPreviewPDFStyle.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in QLPreviewPDFStyle(rawValue: n).rawValue }
}
