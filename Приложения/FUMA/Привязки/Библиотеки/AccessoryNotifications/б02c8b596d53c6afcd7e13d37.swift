// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AccessoryNotifications
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б02c8b596d53c6afcd7e13d37() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AccessoryNotifications.AccessoryNotification.File.type(AccessoryNotification.File)", "UniformTypeIdentifiers.UTType", "{ $0.type } as @MainActor @Sendable (AccessoryNotification.File) -> UniformTypeIdentifiers.UTType", { $0.type } as @MainActor @Sendable (AccessoryNotification.File) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
