// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVKit
import Foundation
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б23fb8124083f68bf94bc1e3e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVKit.AVPlaybackUserInterfaceContentArtwork.artwork(url:Foundation.URL,contentType:UniformTypeIdentifiers.UTType,size:CGSize)", "AVPlaybackUserInterfaceContentURLArtwork", "{ AVPlaybackUserInterfaceContentArtwork.artwork(url: $0, contentType: $1, size: $2) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType, CGSize) -> AVPlaybackUserInterfaceContentURLArtwork", { AVPlaybackUserInterfaceContentArtwork.artwork(url: $0, contentType: $1, size: $2) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType, CGSize) -> AVPlaybackUserInterfaceContentURLArtwork, зависимости: ["UniformTypeIdentifiers"])
        добавить("AVKit.AVPlaybackUserInterfaceContentURLArtwork.contentType(AVPlaybackUserInterfaceContentURLArtwork)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (AVPlaybackUserInterfaceContentURLArtwork) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (AVPlaybackUserInterfaceContentURLArtwork) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
    }
}
