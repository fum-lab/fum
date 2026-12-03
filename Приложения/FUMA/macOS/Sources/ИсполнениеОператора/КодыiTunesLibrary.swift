// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import iTunesLibrary

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыiTunesLibrary() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("iTunesLibrary.ITLibArtworkFormat.rawValue(ITLibArtworkFormat)", "UInt", "{ $0.rawValue } as @Sendable (ITLibArtworkFormat) -> UInt", { $0.rawValue } as @Sendable (ITLibArtworkFormat) -> UInt)
        добавить("iTunesLibrary.ITLibDistinguishedPlaylistKind.rawValue(ITLibDistinguishedPlaylistKind)", "UInt", "{ $0.rawValue } as @Sendable (ITLibDistinguishedPlaylistKind) -> UInt", { $0.rawValue } as @Sendable (ITLibDistinguishedPlaylistKind) -> UInt)
        добавить("iTunesLibrary.ITLibExportFeature.rawValue(ITLibExportFeature)", "UInt", "{ $0.rawValue } as @Sendable (ITLibExportFeature) -> UInt", { $0.rawValue } as @Sendable (ITLibExportFeature) -> UInt)
        добавить("iTunesLibrary.ITLibInitOptions.rawValue(ITLibInitOptions)", "UInt", "{ $0.rawValue } as @Sendable (ITLibInitOptions) -> UInt", { $0.rawValue } as @Sendable (ITLibInitOptions) -> UInt)
        добавить("iTunesLibrary.ITLibMediaItemLocationType.rawValue(ITLibMediaItemLocationType)", "UInt", "{ $0.rawValue } as @Sendable (ITLibMediaItemLocationType) -> UInt", { $0.rawValue } as @Sendable (ITLibMediaItemLocationType) -> UInt)
        добавить("iTunesLibrary.ITLibMediaItemLyricsContentRating.rawValue(ITLibMediaItemLyricsContentRating)", "UInt", "{ $0.rawValue } as @Sendable (ITLibMediaItemLyricsContentRating) -> UInt", { $0.rawValue } as @Sendable (ITLibMediaItemLyricsContentRating) -> UInt)
        добавить("iTunesLibrary.ITLibMediaItemMediaKind.rawValue(ITLibMediaItemMediaKind)", "UInt", "{ $0.rawValue } as @Sendable (ITLibMediaItemMediaKind) -> UInt", { $0.rawValue } as @Sendable (ITLibMediaItemMediaKind) -> UInt)
        добавить("iTunesLibrary.ITLibMediaItemPlayStatus.rawValue(ITLibMediaItemPlayStatus)", "UInt", "{ $0.rawValue } as @Sendable (ITLibMediaItemPlayStatus) -> UInt", { $0.rawValue } as @Sendable (ITLibMediaItemPlayStatus) -> UInt)
        добавить("iTunesLibrary.ITLibPlaylistKind.rawValue(ITLibPlaylistKind)", "UInt", "{ $0.rawValue } as @Sendable (ITLibPlaylistKind) -> UInt", { $0.rawValue } as @Sendable (ITLibPlaylistKind) -> UInt)
    }
}
#endif
