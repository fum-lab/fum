// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import ExtensionFoundation
import Foundation
import XPC

extension КаталогAPI {
    mutating func б94aea96369f05c6813d3b14f() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ExtensionFoundation.AppExtensionProcess.makeXPCSession(AppExtensionProcess) throws", "XPC.XPCSession", "{ try $0.makeXPCSession() } as @MainActor @Sendable (AppExtensionProcess) throws -> XPC.XPCSession", { try $0.makeXPCSession() } as @MainActor @Sendable (AppExtensionProcess) throws -> XPC.XPCSession, зависимости: ["XPC"], главныйАктор: true)
    }
}
