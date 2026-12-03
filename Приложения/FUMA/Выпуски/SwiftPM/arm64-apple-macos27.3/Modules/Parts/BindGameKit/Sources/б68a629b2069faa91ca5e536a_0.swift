// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import GameKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б68a629b2069faa91ca5e536a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("GameKit.GKAccessPoint.frameInScreenCoordinates(GKAccessPoint)", "Foundation.NSRect", "{ $0.frameInScreenCoordinates } as @Sendable (GKAccessPoint) -> Foundation.NSRect", { $0.frameInScreenCoordinates } as @Sendable (GKAccessPoint) -> Foundation.NSRect)
        добавить("GameKit.GKDialogController.shared()", "GKDialogController", "{ GKDialogController.shared() } as @MainActor @Sendable () -> GKDialogController", { GKDialogController.shared() } as @MainActor @Sendable () -> GKDialogController, главныйАктор: true)
    }
}
#endif
