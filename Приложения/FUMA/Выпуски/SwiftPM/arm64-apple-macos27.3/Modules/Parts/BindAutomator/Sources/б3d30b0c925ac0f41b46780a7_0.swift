// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Automator
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3d30b0c925ac0f41b46780a7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Automator.AMBundleAction.view(AMBundleAction)", "AppKit.NSView?", "{ $0.view } as @MainActor @Sendable (AMBundleAction) -> AppKit.NSView?", { $0.view } as @MainActor @Sendable (AMBundleAction) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
