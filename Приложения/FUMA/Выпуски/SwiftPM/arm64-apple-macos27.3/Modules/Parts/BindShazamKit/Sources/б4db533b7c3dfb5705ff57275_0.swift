// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ShazamKit
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4db533b7c3dfb5705ff57275_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ShazamKit.UTType.shazamCustomCatalog()", "UniformTypeIdentifiers.UTType", "{ UniformTypeIdentifiers.UTType.shazamCustomCatalog } as @Sendable () -> UniformTypeIdentifiers.UTType", { UniformTypeIdentifiers.UTType.shazamCustomCatalog } as @Sendable () -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("ShazamKit.UTType.shazamSignature()", "UniformTypeIdentifiers.UTType", "{ UniformTypeIdentifiers.UTType.shazamSignature } as @Sendable () -> UniformTypeIdentifiers.UTType", { UniformTypeIdentifiers.UTType.shazamSignature } as @Sendable () -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
