// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import BrowserEngineKit
import Foundation

@MainActor func примерBrowserEngineKit(_ числа: inout [String: String]) {
    числа["BrowserEngineKit.BEAccessibilityContainerType.init(rawValue:UInt)"] = String(BEAccessibilityContainerType.alert.rawValue as UInt)
    числа["BrowserEngineKit.BEAccessibilityOrientation.init(rawValue:Int)"] = String(BEAccessibilityOrientation.horizontal.rawValue as Int)
    числа["BrowserEngineKit.BEAccessibilityPressedState.init(rawValue:Int)"] = String(BEAccessibilityPressedState.mixed.rawValue as Int)
    числа["BrowserEngineKit.BEGestureType.init(rawValue:Int)"] = String(BEGestureType.doubleTap.rawValue as Int)
    числа["BrowserEngineKit.BESelectionFlags.init(rawValue:UInt)"] = String(BESelectionFlags.phraseBoundaryChanged.rawValue as UInt)
    числа["BrowserEngineKit.BESelectionTouchPhase.init(rawValue:Int)"] = String(BESelectionTouchPhase.ended.rawValue as Int)
}
