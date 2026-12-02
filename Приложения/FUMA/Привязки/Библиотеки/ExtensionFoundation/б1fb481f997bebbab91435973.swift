// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExtensionFoundation
import Foundation

extension КаталогAPI {
    mutating func б1fb481f997bebbab91435973() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionFoundation.AppExtensionPoint.UserInterface.init(Bool)", "AppExtensionPoint.UserInterface", "{ AppExtensionPoint.UserInterface($0) } as @MainActor @Sendable (Bool) -> AppExtensionPoint.UserInterface", { AppExtensionPoint.UserInterface($0) } as @MainActor @Sendable (Bool) -> AppExtensionPoint.UserInterface, главныйАктор: true)
        добавить("ExtensionFoundation.AppExtensionPoint.UserInterface.value(AppExtensionPoint.UserInterface)", "Bool", "{ $0.value } as @MainActor @Sendable (AppExtensionPoint.UserInterface) -> Bool", { $0.value } as @MainActor @Sendable (AppExtensionPoint.UserInterface) -> Bool, главныйАктор: true)
        добавить("ExtensionFoundation.ConnectionHandler.accept(ConnectionHandler,Foundation.NSXPCConnection)", "Bool", "{ $0.accept(connection: $1) } as @MainActor @Sendable (ConnectionHandler, Foundation.NSXPCConnection) -> Bool", { $0.accept(connection: $1) } as @MainActor @Sendable (ConnectionHandler, Foundation.NSXPCConnection) -> Bool, главныйАктор: true)
    }
}
