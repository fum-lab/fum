// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExtensionKit
import Foundation

extension КаталогAPI {
    mutating func б91ac1735852085d089b3e3c9() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionKit.AppExtensionSceneConfiguration.accept(AppExtensionSceneConfiguration,Foundation.NSXPCConnection)", "Bool", "{ $0.accept(connection: $1) } as @MainActor @Sendable (AppExtensionSceneConfiguration, Foundation.NSXPCConnection) -> Bool", { $0.accept(connection: $1) } as @MainActor @Sendable (AppExtensionSceneConfiguration, Foundation.NSXPCConnection) -> Bool, главныйАктор: true)
        добавить("ExtensionKit.PrimitiveAppExtensionScene.debugDescription(PrimitiveAppExtensionScene)", "String", "{ $0.debugDescription } as @MainActor @Sendable (PrimitiveAppExtensionScene) -> String", { $0.debugDescription } as @MainActor @Sendable (PrimitiveAppExtensionScene) -> String, главныйАктор: true)
    }
}
