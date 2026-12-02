// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MusicKit
import ShazamKit

extension КаталогAPI {
    mutating func бf51a41eec8188662a973b6e6() {
        часть0()
    }

    private mutating func часть0() {
        добавитьОжидание("ShazamKit.SHMediaItem.songs(SHMediaItem) async throws", "[MusicKit.Song]", "{ try await $0.songs() } as @Sendable (SHMediaItem) async throws -> [MusicKit.Song]", { try await $0.songs() } as @Sendable (SHMediaItem) async throws -> [MusicKit.Song], зависимости: ["MusicKit"])
    }
}
