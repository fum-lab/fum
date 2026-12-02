// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func модуль275() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HealthKit.HKAttachment.contentType(HKAttachment)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (HKAttachment) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (HKAttachment) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
    }
}
