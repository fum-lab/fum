// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation
import ObjectiveC

extension КаталогAPI {
    mutating func б606836bf634fb0e252b4626a() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVLegibleMediaOptionsMenuState.enabled(AVLegibleMediaOptionsMenuState)", "ObjectiveC.ObjCBool", "{ $0.enabled } as @Sendable (AVLegibleMediaOptionsMenuState) -> ObjectiveC.ObjCBool", { $0.enabled } as @Sendable (AVLegibleMediaOptionsMenuState) -> ObjectiveC.ObjCBool, зависимости: ["ObjectiveC"])
        добавить("AVKit.AVLegibleMediaOptionsMenuState.init(enabled:ObjectiveC.ObjCBool,reason:AVLegibleMediaOptionsMenuController.StateChangeReason)", "AVLegibleMediaOptionsMenuState", "{ AVLegibleMediaOptionsMenuState(enabled: $0, reason: $1) } as @Sendable (ObjectiveC.ObjCBool, AVLegibleMediaOptionsMenuController.StateChangeReason) -> AVLegibleMediaOptionsMenuState", { AVLegibleMediaOptionsMenuState(enabled: $0, reason: $1) } as @Sendable (ObjectiveC.ObjCBool, AVLegibleMediaOptionsMenuController.StateChangeReason) -> AVLegibleMediaOptionsMenuState, зависимости: ["ObjectiveC"])
    }
}
