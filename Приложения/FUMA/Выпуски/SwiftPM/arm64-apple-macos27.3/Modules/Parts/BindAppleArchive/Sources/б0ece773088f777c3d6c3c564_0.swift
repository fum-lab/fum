// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppleArchive
import Compression
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б0ece773088f777c3d6c3c564_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppleArchive.ArchiveCompression.init(algo:Compression.Algorithm)", "ArchiveCompression", "{ ArchiveCompression(algo: $0) } as @MainActor @Sendable (Compression.Algorithm) -> ArchiveCompression", { ArchiveCompression(algo: $0) } as @MainActor @Sendable (Compression.Algorithm) -> ArchiveCompression, зависимости: ["Compression"], главныйАктор: true)
    }
}
#endif
