// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExtensionKit
import Foundation

extension КаталогAPI {
    mutating func б66828acbcc3c3bf91d1ba068() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionKit.EXHostViewController.Configuration.sceneID(EXHostViewController.Configuration)", "String", "{ $0.sceneID } as @MainActor @Sendable (EXHostViewController.Configuration) -> String", { $0.sceneID } as @MainActor @Sendable (EXHostViewController.Configuration) -> String, главныйАктор: true)
        добавить("ExtensionKit.EXHostViewController.configuration(EXHostViewController)", "EXHostViewController.Configuration?", "{ $0.configuration } as @MainActor @Sendable (EXHostViewController) -> EXHostViewController.Configuration?", { $0.configuration } as @MainActor @Sendable (EXHostViewController) -> EXHostViewController.Configuration?, главныйАктор: true)
        добавитьИзменение("ExtensionKit.EXHostViewController.configuration(EXHostViewController,EXHostViewController.Configuration?) set", "Void", "{ $0.configuration = $1 } as @MainActor @Sendable (inout EXHostViewController, EXHostViewController.Configuration?) -> Void", { $0.configuration = $1 } as @MainActor @Sendable (inout EXHostViewController, EXHostViewController.Configuration?) -> Void, главныйАктор: true)
        добавить("ExtensionKit.EXHostViewController.makeXPCConnection(EXHostViewController) throws", "Foundation.NSXPCConnection", "{ try $0.makeXPCConnection() } as @MainActor @Sendable (EXHostViewController) throws -> Foundation.NSXPCConnection", { try $0.makeXPCConnection() } as @MainActor @Sendable (EXHostViewController) throws -> Foundation.NSXPCConnection, главныйАктор: true)
    }
}
