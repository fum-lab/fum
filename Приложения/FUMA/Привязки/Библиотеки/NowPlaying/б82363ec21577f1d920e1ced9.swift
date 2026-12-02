// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import NowPlaying

extension КаталогAPI {
    mutating func б82363ec21577f1d920e1ced9() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NowPlaying.ArtworkRepresentation.init(cgImage:CoreGraphics.CGImage) throws", "ArtworkRepresentation", "{ try ArtworkRepresentation(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) throws -> ArtworkRepresentation", { try ArtworkRepresentation(cgImage: $0) } as @MainActor @Sendable (CoreGraphics.CGImage) throws -> ArtworkRepresentation, зависимости: ["CoreGraphics"], главныйАктор: true)
    }
}
