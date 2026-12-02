// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AccessoryNotifications
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль40() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AccessoryNotifications.AccessoryNotification.File.type(AccessoryNotification.File)", "UniformTypeIdentifiers.UTType", "{ $0.type } as @MainActor @Sendable (AccessoryNotification.File) -> UniformTypeIdentifiers.UTType", { $0.type } as @MainActor @Sendable (AccessoryNotification.File) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
