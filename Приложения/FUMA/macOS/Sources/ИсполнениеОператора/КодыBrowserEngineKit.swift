// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import BrowserEngineKit
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыBrowserEngineKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("BrowserEngineKit.BEAccessibilityContainerType.rawValue(BEAccessibilityContainerType)", "UInt", "{ $0.rawValue } as @Sendable (BEAccessibilityContainerType) -> UInt", { $0.rawValue } as @Sendable (BEAccessibilityContainerType) -> UInt)
        добавить("BrowserEngineKit.BEAccessibilityOrientation.rawValue(BEAccessibilityOrientation)", "Int", "{ $0.rawValue } as @Sendable (BEAccessibilityOrientation) -> Int", { $0.rawValue } as @Sendable (BEAccessibilityOrientation) -> Int)
        добавить("BrowserEngineKit.BEAccessibilityPressedState.rawValue(BEAccessibilityPressedState)", "Int", "{ $0.rawValue } as @Sendable (BEAccessibilityPressedState) -> Int", { $0.rawValue } as @Sendable (BEAccessibilityPressedState) -> Int)
        добавить("BrowserEngineKit.BEGestureType.rawValue(BEGestureType)", "Int", "{ $0.rawValue } as @Sendable (BEGestureType) -> Int", { $0.rawValue } as @Sendable (BEGestureType) -> Int)
        добавить("BrowserEngineKit.BESelectionFlags.rawValue(BESelectionFlags)", "UInt", "{ $0.rawValue } as @Sendable (BESelectionFlags) -> UInt", { $0.rawValue } as @Sendable (BESelectionFlags) -> UInt)
        добавить("BrowserEngineKit.BESelectionTouchPhase.rawValue(BESelectionTouchPhase)", "Int", "{ $0.rawValue } as @Sendable (BESelectionTouchPhase) -> Int", { $0.rawValue } as @Sendable (BESelectionTouchPhase) -> Int)
    }
}
#endif
