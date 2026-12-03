// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import HealthKit
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бa6949f6ab2a304df11467543_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("HealthKit.HKAttachment.contentType(HKAttachment)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (HKAttachment) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (HKAttachment) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
