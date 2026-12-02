// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExtensionKit
import Foundation

extension КаталогAPI {
    mutating func модуль242() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionKit.AppExtensionSceneConfiguration.accept(AppExtensionSceneConfiguration,Foundation.NSXPCConnection)", "Bool", "{ $0.accept(connection: $1) } as @MainActor @Sendable (AppExtensionSceneConfiguration, Foundation.NSXPCConnection) -> Bool", { $0.accept(connection: $1) } as @MainActor @Sendable (AppExtensionSceneConfiguration, Foundation.NSXPCConnection) -> Bool, главныйАктор: true)
        добавить("ExtensionKit.EXHostViewController.Configuration.sceneID(EXHostViewController.Configuration)", "String", "{ $0.sceneID } as @MainActor @Sendable (EXHostViewController.Configuration) -> String", { $0.sceneID } as @MainActor @Sendable (EXHostViewController.Configuration) -> String, главныйАктор: true)
        добавить("ExtensionKit.EXHostViewController.configuration(EXHostViewController)", "EXHostViewController.Configuration?", "{ $0.configuration } as @MainActor @Sendable (EXHostViewController) -> EXHostViewController.Configuration?", { $0.configuration } as @MainActor @Sendable (EXHostViewController) -> EXHostViewController.Configuration?, главныйАктор: true)
        добавитьИзменение("ExtensionKit.EXHostViewController.configuration(EXHostViewController,EXHostViewController.Configuration?) set", "Void", "{ $0.configuration = $1 } as @MainActor @Sendable (inout EXHostViewController, EXHostViewController.Configuration?) -> Void", { $0.configuration = $1 } as @MainActor @Sendable (inout EXHostViewController, EXHostViewController.Configuration?) -> Void, главныйАктор: true)
        добавить("ExtensionKit.EXHostViewController.makeXPCConnection(EXHostViewController) throws", "Foundation.NSXPCConnection", "{ try $0.makeXPCConnection() } as @MainActor @Sendable (EXHostViewController) throws -> Foundation.NSXPCConnection", { try $0.makeXPCConnection() } as @MainActor @Sendable (EXHostViewController) throws -> Foundation.NSXPCConnection, главныйАктор: true)
        добавить("ExtensionKit.PrimitiveAppExtensionScene.debugDescription(PrimitiveAppExtensionScene)", "String", "{ $0.debugDescription } as @MainActor @Sendable (PrimitiveAppExtensionScene) -> String", { $0.debugDescription } as @MainActor @Sendable (PrimitiveAppExtensionScene) -> String, главныйАктор: true)
    }
}
