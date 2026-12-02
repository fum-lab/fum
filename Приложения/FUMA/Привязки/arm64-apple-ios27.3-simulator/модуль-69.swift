// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppleArchive
import Compression
import Foundation

extension КаталогAPI {
    mutating func модуль69() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppleArchive.ArchiveCompression.init(algo:Compression.Algorithm)", "ArchiveCompression", "{ ArchiveCompression(algo: $0) } as @MainActor @Sendable (Compression.Algorithm) -> ArchiveCompression", { ArchiveCompression(algo: $0) } as @MainActor @Sendable (Compression.Algorithm) -> ArchiveCompression, зависимости: ["Compression"], главныйАктор: true)
    }
}
