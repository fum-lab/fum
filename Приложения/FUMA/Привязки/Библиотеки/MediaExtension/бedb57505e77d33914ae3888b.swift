// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaExtension
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func бedb57505e77d33914ae3888b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaExtension.MEByteSource.contentType(MEByteSource)", "UniformTypeIdentifiers.UTType?", "{ $0.contentType } as @Sendable (MEByteSource) -> UniformTypeIdentifiers.UTType?", { $0.contentType } as @Sendable (MEByteSource) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"])
    }
}
