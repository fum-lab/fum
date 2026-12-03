// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б606836bf634fb0e252b4626a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVLegibleMediaOptionsMenuState.enabled(AVLegibleMediaOptionsMenuState)", "ObjectiveC.ObjCBool", "{ $0.enabled } as @Sendable (AVLegibleMediaOptionsMenuState) -> ObjectiveC.ObjCBool", { $0.enabled } as @Sendable (AVLegibleMediaOptionsMenuState) -> ObjectiveC.ObjCBool, зависимости: ["ObjectiveC"])
        добавить("AVKit.AVLegibleMediaOptionsMenuState.init(enabled:ObjectiveC.ObjCBool,reason:AVLegibleMediaOptionsMenuController.StateChangeReason)", "AVLegibleMediaOptionsMenuState", "{ AVLegibleMediaOptionsMenuState(enabled: $0, reason: $1) } as @Sendable (ObjectiveC.ObjCBool, AVLegibleMediaOptionsMenuController.StateChangeReason) -> AVLegibleMediaOptionsMenuState", { AVLegibleMediaOptionsMenuState(enabled: $0, reason: $1) } as @Sendable (ObjectiveC.ObjCBool, AVLegibleMediaOptionsMenuController.StateChangeReason) -> AVLegibleMediaOptionsMenuState, зависимости: ["ObjectiveC"])
    }
}
#endif
