// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import MusicKit
import ShazamKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бf51a41eec8188662a973b6e6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ShazamKit.SHMediaItem.songs(SHMediaItem) async throws", "[MusicKit.Song]", "{ try await $0.songs() } as @Sendable (SHMediaItem) async throws -> [MusicKit.Song]", { try await $0.songs() } as @Sendable (SHMediaItem) async throws -> [MusicKit.Song], зависимости: ["MusicKit"])
    }
}
#endif
