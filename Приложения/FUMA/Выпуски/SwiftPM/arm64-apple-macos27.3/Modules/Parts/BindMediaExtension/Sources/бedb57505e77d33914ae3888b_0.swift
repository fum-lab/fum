// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaExtension
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бedb57505e77d33914ae3888b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaExtension.MEByteSource.contentType(MEByteSource)", "UniformTypeIdentifiers.UTType?", "{ $0.contentType } as @Sendable (MEByteSource) -> UniformTypeIdentifiers.UTType?", { $0.contentType } as @Sendable (MEByteSource) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
