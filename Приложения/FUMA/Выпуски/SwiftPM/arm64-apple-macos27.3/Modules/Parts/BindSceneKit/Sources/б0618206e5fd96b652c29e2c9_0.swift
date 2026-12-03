// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0618206e5fd96b652c29e2c9_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNView.Option.preferredRenderingAPI()", "SCNView.Option", "{ SCNView.Option.preferredRenderingAPI } as @Sendable () -> SCNView.Option", { SCNView.Option.preferredRenderingAPI } as @Sendable () -> SCNView.Option)
    }
}
#endif
