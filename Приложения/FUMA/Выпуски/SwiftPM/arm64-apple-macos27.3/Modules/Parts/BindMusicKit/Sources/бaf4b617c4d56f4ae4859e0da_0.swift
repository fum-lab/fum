// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import MusicKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бaf4b617c4d56f4ae4859e0da_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MusicKit.Artwork.backgroundColor(Artwork)", "CoreGraphics.CGColor?", "{ $0.backgroundColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?", { $0.backgroundColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
        добавить("MusicKit.Artwork.primaryTextColor(Artwork)", "CoreGraphics.CGColor?", "{ $0.primaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?", { $0.primaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
        добавить("MusicKit.Artwork.quaternaryTextColor(Artwork)", "CoreGraphics.CGColor?", "{ $0.quaternaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?", { $0.quaternaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
        добавить("MusicKit.Artwork.secondaryTextColor(Artwork)", "CoreGraphics.CGColor?", "{ $0.secondaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?", { $0.secondaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
        добавить("MusicKit.Artwork.tertiaryTextColor(Artwork)", "CoreGraphics.CGColor?", "{ $0.tertiaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?", { $0.tertiaryTextColor } as @Sendable (Artwork) -> CoreGraphics.CGColor?, зависимости: ["CoreGraphics"])
    }
}
#endif
